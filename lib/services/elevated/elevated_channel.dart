// 提权通道客户端（与 windows/elevated_helper 配套）。
//
// 握手方式（Dart 在 Windows 上不支持命名管道客户端，故用临时文件）：
//  - 生成一次性 token（≥16 位十六进制），用于请求/响应临时文件名，防本地搭线；
//  - 将白名单 JSON 请求写入 %TEMP% 下 token 命名的临时文件；
//  - 通过 PowerShell Start-Process -Verb RunAs 拉起 SysMasterPro.Elevated.exe（弹一次 UAC），
//    传入 token、请求文件、响应文件路径，-Wait 等待其执行完；
//  - 读取响应临时文件解析结果；完成后清理两文件。
//
// 仅用于高权限系统操作（停/启服务、杀进程等）；标准用户操作仍走 CommandExecutor.run。

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// 提权代理返回结果。
class ElevatedResult {
  final bool ok;
  final String detail;

  ElevatedResult({required this.ok, required this.detail});
}

class ElevatedChannel {
  /// 与主程序同目录的提权代理文件名。
  static const String _helperName = 'SysMasterPro.Elevated.exe';

  /// 生成一次性 token（≥16 位十六进制）。
  static String _generateToken() {
    final rng = Random.secure();
    final buf = List<int>.generate(16, (_) => rng.nextInt(256));
    return buf.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static String _tempPath(String token, String suffix) {
    final dir = Directory.systemTemp.path;
    // 文件名含 token，降低被猜测/搭线的可能
    return '$dir\\sysmaster_elevated_${token}_$suffix.json';
  }

  /// 以管理员权限执行一条白名单操作。
  ///
  /// [op] 白名单操作名（stopService/startService/killProcess/
  /// setServiceStartType/killProcessByName）。
  /// [arg] 已校验的参数（服务名、PID、"服务名,启动类型" 或映像名）。
  /// 返回 [ElevatedResult]；拉起失败或通信失败时 ok=false。
  static Future<ElevatedResult> invoke(String op, String arg) async {
    if (!Platform.isWindows) {
      return ElevatedResult(ok: false, detail: '仅 Windows 支持提权代理');
    }

    final token = _generateToken();
    final reqPath = _tempPath(token, 'req');
    final respPath = _tempPath(token, 'resp');

    // 写请求
    final req = jsonEncode({'op': op, 'arg': arg});
    try {
      await File(reqPath).writeAsString(req);
    } on Exception catch (e) {
      return ElevatedResult(ok: false, detail: '写请求失败: $e');
    }

    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final helperPath = '$exeDir\\$_helperName';
    if (!File(helperPath).existsSync()) {
      await _cleanup(reqPath, respPath);
      return ElevatedResult(ok: false, detail: '未找到提权代理: $helperPath');
    }

    // 以 runas 拉起（弹 UAC），-Wait 等其执行完并写回响应文件
    try {
      final startResult = await Process.run('powershell.exe', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        'Start-Process',
        '-FilePath',
        '"$helperPath"',
        '-ArgumentList',
        '"$token","$reqPath","$respPath"',
        '-Verb',
        'RunAs',
        '-Wait',
      ]).timeout(
        const Duration(seconds: 60),
        onTimeout: () => ProcessResult(1, -1, '', 'UAC 超时'),
      );
      if (startResult.exitCode != 0) {
        await _cleanup(reqPath, respPath);
        return ElevatedResult(ok: false, detail: '提权代理启动失败');
      }

      // 读取响应（代理可能略慢，给一点轮询缓冲）
      final respContent = await _readResponse(respPath);
      await _cleanup(reqPath, respPath);
      if (respContent == null || respContent.isEmpty) {
        return ElevatedResult(ok: false, detail: '提权代理无响应');
      }
      final decoded = jsonDecode(respContent);
      if (decoded is! Map<String, dynamic>) {
        return ElevatedResult(ok: false, detail: '提权代理返回格式错误');
      }
      final map = decoded;
      return ElevatedResult(
        ok: map['ok'] as bool? ?? false,
        detail: (map['detail'] as String?) ?? '',
      );
    } on Object catch (e) {
      await _cleanup(reqPath, respPath);
      return ElevatedResult(ok: false, detail: '提权通信失败: $e');
    }
  }

  static Future<String?> _readResponse(String respPath) async {
    for (var i = 0; i < 20; i++) {
      final f = File(respPath);
      if (await f.exists()) {
        final c = await f.readAsString();
        if (c.trim().isNotEmpty) return c;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return null;
  }

  static Future<void> _cleanup(String reqPath, String respPath) async {
    for (final p in [reqPath, respPath]) {
      try {
        final f = File(p);
        if (await f.exists()) await f.delete();
      } on Exception {
        // 忽略清理失败
      }
    }
  }
}
