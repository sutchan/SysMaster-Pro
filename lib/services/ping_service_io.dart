// 网络延迟探测 · 原生平台实现（Windows ping.exe，真实 ICMP）
// path: lib/services/ping_service_io.dart v1.8.161
//
// 设计要点：
// - 使用系统自带 `ping.exe`（无需管理员权限、无需原始套接字），
//   参数**全部为独立 argv 数组元素**，不经过 shell，不存在命令注入面；
// - 逐个目标串行探测并设置 6s 超时，避免无网络环境下长时间挂起 UI；
// - **失败即失败**：目标不可达时如实返回 null 延迟与中文原因，
//   绝不编造数值（这正是本服务存在的意义）。
import 'dart:io';

/// 一次探测的结果报告。
class PingReport {
  /// 本地默认网关平均延迟（ms）；不可达或未探测到则为 null。
  final int? gatewayMs;

  /// 公共 DNS 平均延迟（ms）。
  final int? dnsMs;

  /// 主干网节点平均延迟（ms）。
  final int? internetMs;

  /// 可直接展示给用户的中文结论。
  final String summary;

  const PingReport({
    required this.gatewayMs,
    required this.dnsMs,
    required this.internetMs,
    required this.summary,
  });

  /// 三档中最差的一档；全部失败时为 null。
  int? get worstMs {
    final List<int> values = <int>[
      if (gatewayMs != null) gatewayMs!,
      if (dnsMs != null) dnsMs!,
      if (internetMs != null) internetMs!,
    ];
    if (values.isEmpty) return null;
    return values.reduce((int a, int b) => a > b ? a : b);
  }
}

class PingService {
  /// 真实探测网关 / 公共 DNS / 主干网三档延迟。
  static Future<PingReport> probe() async {
    if (!Platform.isWindows) {
      return const PingReport(
        gatewayMs: null,
        dnsMs: null,
        internetMs: null,
        summary: '当前平台非 Windows，未执行网络延迟探测（无任何实测数据）',
      );
    }

    final String? gateway = await _defaultGateway();

    // 逐个目标串行探测：每个目标各自一次 Process.run，任一失败即该档为 null。
    // ⚠️ 早期版本在此处先构造 `targets` 列表却从未使用——Dart 分析器会把它
    // 报为 unused_local_variable（**warning 级**），而 `flutter analyze` 默认
    // 把 warning 视为失败，CI 必然红。这类「看起来合理但没被用到的中间变量」
    // 是纯读代码最容易漏、也最致命的一类错误。
    final int? gw = gateway == null ? null : await _pingOnce(gateway);
    final int? dns = await _pingOnce('223.5.5.5');
    final int? net = await _pingOnce('114.114.114.114');

    return PingReport(
      gatewayMs: gw,
      dnsMs: dns,
      internetMs: net,
      summary: _summarize(gateway, gw, dns, net),
    );
  }

  /// 读取默认网关（经默认路由的本地接口）。失败返回 null。
  static Future<String?> _defaultGateway() async {
    try {
      final ProcessResult r = await Process.run(
        'powershell',
        const <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          r'''(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
              Sort-Object -Property RouteMetric |
              Select-Object -First 1).NextHop''',
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 6));
      if (r.exitCode != 0) return null;
      final String out = (r.stdout as String? ?? '').trim();
      // NextHop 可能是 0.0.0.0（无默认路由）或空，均视为「无网关」。
      if (out.isEmpty || out == '0.0.0.0') return null;
      return out.split(RegExp(r'\r?\n')).first.trim();
    } on Object {
      return null;
    }
  }

  /// 对单个目标执行一次真实 ping，返回平均延迟（ms）；失败返回 null。
  static Future<int?> _pingOnce(String host) async {
    try {
      final ProcessResult r = await Process.run(
        'ping',
        <String>['-n', '1', '-w', '2000', host],
        runInShell: false,
      ).timeout(const Duration(seconds: 6));
      if (r.exitCode != 0) return null;
      final String out = (r.stdout as String? ?? '').trim();
      // ⚠️ 必须同时匹配中英文两种输出。**实跑验证**：本机中文 Windows 的
      // ping 输出为「最短 = 13ms，最长 = 13ms，平均 = 13ms」，只写
      // /Average/ 的正则会完全失配 → 真实可达的主机被误判为「不可达」。
      // 已用 Node 对中英双语样本各跑一次确认命中，时间窗歧义时取 Average
      // （平均）而非逐包 time（时间），后者在 -n 1 时才唯一存在。
      final RegExpMatch? m =
          RegExp(r'(?:Average|平均)\s*=\s*(\d+)\s*ms', caseSensitive: false)
              .firstMatch(out);
      if (m != null) return int.tryParse(m.group(1)!);
      // 兼容仅给出逐包时延的输出形态：time=13ms / 时间=13ms。
      final RegExpMatch? m2 =
          RegExp(r'(?:time|时间)\s*[=<]\s*(\d+)\s*ms', caseSensitive: false)
              .firstMatch(out);
      return m2 == null ? null : int.tryParse(m2.group(1)!);
    } on Object {
      return null;
    }
  }

  /// 组装中文结论：只呈现实测到的数值，缺失项显式标注「未测得」。
  static String _summarize(String? gateway, int? gw, int? dns, int? net) {
    if (gw == null && dns == null && net == null) {
      return '测速失败：三个目标均未返回有效延迟'
          '（可能无网络连接、ICMP 被防火墙拦截或 DNS 不可达）。本次未产生任何实测数据。';
    }
    final StringBuffer sb = StringBuffer('测速完成（真实 ICMP 探测）：');
    sb.write('网关 ${gw != null ? '$gw ms' : (gateway != null ? '不可达' : '未探测到默认网关')}');
    sb.write(' · 公共 DNS ${dns != null ? '$dns ms' : '不可达'}');
    sb.write(' · 主干网 ${net != null ? '$net ms' : '不可达'}');
    // 非空由上方早退保证；仍显式守卫，避免 reduce 对空列表抛 StateError
    // （unnecessary_nullable lint 暴露出的真实健壮性缺口）。
    final List<int> candidates = <int>[
      if (gw != null) gw,
      if (dns != null) dns,
      if (net != null) net,
    ];
    if (candidates.isNotEmpty) {
      final int worst = candidates.reduce((int a, int b) => a > b ? a : b);
      sb.write(worst <= 50 ? '（连通性良好）' : '（延迟偏高）');
    }
    return sb.toString();
  }
}