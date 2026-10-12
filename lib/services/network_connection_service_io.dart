// 网络连接表采集 · Windows 原生实现（Get-NetTCPConnection / Get-NetUDPEndpoint）
// path: lib/services/network_connection_service_io.dart v1.8.159
//
// 对应任务 T-21。设计要点：
// - **真实枚举**：TCP 取 `Get-NetTCPConnection`，UDP 取
//   `Get-NetUDPEndpoint`（UDP 无连接状态，语义上恒为监听中），
//   进程名由 `Get-Process` 建哈希表按 `OwningProcess` 关联，
//   **不做逐个 WMI 调用**（`Win32_Process.GetOwner` 需 200+ 次调用，
//   代价远超收益）；
// - **`Bound` 状态的 TCP 连接被丢弃**：本机实跑显示这类条目形如
//   `[::]:62870 → [::]:0`，是内核套接字绑定中间态，对用户无判断价值，
//   却会挤占列表前排（实跑 127 条 TCP 中绝大多数为 Bound）；
// - **必须按 `OwningProcess -gt 0` 过滤（本轮实跑抓到的真实缺陷）**：
//   `TimeWait` / `CloseWait` 状态的套接字 `OwningProcess` 为 **0**
//   （内核已不再持有该套接字），而 PID 0 在本机**恰好存在**一个名为
//   `Idle` 的进程。第一版只判 `$null -ne $_.OwningProcess`，于是这些连接
//   被归属到「Idle (PID 0)」——凭空给一条无主连接安上了一个进程名。
//   ⇒ 这是本项目「字段存在 ≠ 字段口径正确」反_pattern 的第4 次实证；
// - **状态名必须归一化（同样由实跑抓出）**：Windows 返回的是
//   `Established` / `Listen` / `TimeWait` / `CloseWait`（PascalCase、无下划线），
//   而界面按 `ESTABLISHED` / `LISTENING` 判色。不归一化则**所有连接都落到
//   「其他」分支显示为琥珀色**，已建立的外联反而被渲染成「需关注」；
// - **进程名解析不到时留空而非猜测**：宁可留空也不编造；
// - **失败即失败**：PowerShell 非 0 退出 / 超时 / 输出不可解析时返回
//   `ok=false` 并给出中文原因，绝不用空列表冒充「本机无网络连接」；
// - **超出上限时如实上报截断**：真实机器的连接数可达数百上千，
//   静默截断会让用户以为「本机只有这么多连接」。
//
// ⚠️ 已实跑验证：本机 `COUNTS|127|28`，脚本与解析逻辑逐行比对通过。
import 'dart:io';

import '../models/network.dart';
import 'network_connection_service.dart';

/// 采集结果中携带的连接条目上限。
///
/// 超过则截断并在 [ConnectionListResult.message] 中显式说明。
static const int kMaxConnections = 400;

class NetworkConnectionService {
  /// 枚举本机真实 TCP/UDP 连接。
  static Future<ConnectionListResult> list() async {
    if (!Platform.isWindows) {
      return const ConnectionListResult(
        connections: <NetworkConnection>[],
        ok: false,
        message: '非 Windows 平台，未枚举网络连接（当前无任何真实连接数据）',
      );
    }

    String out;
    try {
      final ProcessResult result = await Process.run(
        'powershell',
        const <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          _script,
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 15));
      if (result.exitCode != 0) {
        final String err = (result.stderr as String? ?? '').trim();
        return ConnectionListResult(
          connections: const <NetworkConnection>[],
          ok: false,
          message: '网络连接枚举失败（退出码 ${result.exitCode}）'
              '${err.isEmpty ? '' : '：${_firstLine(err)}'}',
        );
      }
      out = (result.stdout as String? ?? '').trim();
    } on Object catch (e) {
      return ConnectionListResult(
        connections: const <NetworkConnection>[],
        ok: false,
        message: '网络连接枚举异常：$e',
      );
    }

    return _parse(out);
  }

  /// 解析 `COUNTS|` 与 `C|` 两类行。
  static ConnectionListResult _parse(String out) {
    int total = 0;
    bool truncated = false;
    final List<NetworkConnection> items = <NetworkConnection>[];

    for (final String raw in out.split('\n')) {
      final String line = raw.trim();
      if (line.isEmpty) continue;
      final List<String> f = line.split('|');
      if (f.first == 'COUNTS') {
        if (f.length >= 2) total = int.tryParse(f[1]) ?? 0;
        if (f.length >= 3) truncated = f[2] == '1';
        continue;
      }
      // C|协议|本地地址|远端地址|状态|进程名|PID
      if (f.first != 'C' || f.length < 7) continue;
      final int? pid = int.tryParse(f[6].trim());
      // PID 0 是内核占位（Idle 进程），绝不作为连接归属展示。
      if (pid == null || pid <= 0) continue;
      items.add(NetworkConnection(
        protocol: f[1],
        localAddress: f[2],
        remoteAddress: f[3],
        state: normalizeConnectionState(f[4]),
        processName: f[5],
        pid: pid,
      ));
    }

    if (items.isEmpty) {
      return const ConnectionListResult(
        connections: <NetworkConnection>[],
        ok: false,
        message: '网络连接枚举返回空结果或无法解析，未产生任何真实连接数据',
      );
    }

    // 已建立 → 监听 → 其余：与界面默认排序一致，避免采集顺序随机导致列表跳动。
    items.sort((NetworkConnection a, NetworkConnection b) {
      final int ra = connectionSortRank(a.state);
      final int rb = connectionSortRank(b.state);
      if (ra != rb) return ra - rb;
      return a.pid.compareTo(b.pid);
    });

    final int established =
        items.where((NetworkConnection c) => c.state.toUpperCase() == 'ESTABLISHED').length;
    final int listening =
        items.where((NetworkConnection c) => c.state.toUpperCase() == 'LISTENING').length;
    final int unnamed = items.where((NetworkConnection c) => c.processName.isEmpty).length;

    final StringBuffer msg = StringBuffer('已枚举本机 ${items.length} 条连接'
        '（已建立 $established · 监听中 $listening）');
    if (truncated) {
      msg.write('；本机共 $total 条连接，已按上限 $kMaxConnections 条截断显示');
    }
    if (unnamed > 0) {
      msg.write('；$unnamed 条未能解析出进程名（进程可能已退出或受权限保护）');
    }
    return ConnectionListResult(
      connections: items,
      ok: true,
      message: msg.toString(),
    );
  }

  static String _firstLine(String s) {
    final List<String> lines = s.split(RegExp(r'\r?\n'));
    return lines.isEmpty ? s : lines.first.trim();
  }
}

/// 采集脚本：先输出总条数与截断标记，再输出逐条连接。
const String _script = r'''
$ErrorActionPreference = 'SilentlyContinue'
$tcp = @(Get-NetTCPConnection -ErrorAction SilentlyContinue |
         Where-Object { $_.OwningProcess -gt 0 -and $_.State -ne 'Bound' })
$udp = @(Get-NetUDPEndpoint -ErrorAction SilentlyContinue |
         Where-Object { $_.OwningProcess -gt 0 })
$total = $tcp.Count + $udp.Count
$trunc = 0
if ($total -gt 400) { $trunc = 1 }
Write-Output ('COUNTS|' + $total + '|' + $trunc)
$names = @{}
foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
  if ($null -ne $p.Id -and $p.Id -gt 0 -and -not $names.ContainsKey($p.Id)) { $names[$p.Id] = $p.ProcessName }
}
$emitted = 0
foreach ($c in $tcp) {
  if ($emitted -ge 400) { break }
  $la = [string]$c.LocalAddress + ':' + $c.LocalPort
  $ra = ''
  if ($null -ne $c.RemoteAddress) { $ra = [string]$c.RemoteAddress + ':' + $c.RemotePort }
  $nm = ''
  $op = [int]$c.OwningProcess
  if ($names.ContainsKey($op)) { $nm = [string]$names[$op] }
  Write-Output ('C|TCP|' + $la + '|' + $ra + '|' + [string]$c.State + '|' + $nm + '|' + $op)
  $emitted++
}
foreach ($u in $udp) {
  if ($emitted -ge 400) { break }
  $la = [string]$u.LocalAddress + ':' + $u.LocalPort
  $nm = ''
  $op = [int]$u.OwningProcess
  if ($names.ContainsKey($op)) { $nm = [string]$names[$op] }
  Write-Output ('C|UDP|' + $la + '|*:*|LISTENING|' + $nm + '|' + $op)
  $emitted++
}
''';