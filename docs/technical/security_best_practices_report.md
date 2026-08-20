# SysMaster-Pro 安全最佳实践审查报告

**项目**: SysMaster-Pro
**版本**: 1.8.14
**审查日期**: 2026-08-20（原审查 2026-06-18，基线 v1.4.1）
**审查范围**: Flutter Windows 应用程序
**报告类型**: 安全漏洞与风险评估（含未来攻击面评估）

---

## 执行摘要

本次安全审查对 SysMaster-Pro 项目进行了全面的安全最佳实践分析。该应用是一个 Windows 系统性能优化工具，需要执行系统级命令来管理进程、服务和系统设置。

**主要发现**:
- 发现 **4 个高危漏洞** (命令注入风险)
- 发现 **3 个中危漏洞** (输入验证不足)
- 发现 **3 个低危漏洞** (信息泄露和资源管理)

**整体风险评估**: 中高风险

该应用由于需要执行系统命令来管理系统进程和服务，因此命令注入是最严重的安全威胁。建议优先修复高危漏洞，以防止潜在的恶意利用。

---

## 严重程度定义

| 级别 | 说明 |
|------|------|
| **严重 (Critical)** | 立即修复，可能导致系统完全被攻击者控制 |
| **高危 (High)** | 尽快修复，可能导致系统安全被绕过 |
| **中危 (Medium)** | 适时修复，可能导致信息泄露或有限攻击 |
| **低危 (Low)** | 建议修复，可能导致次要问题或最佳实践偏离 |

---

## 高危漏洞

### SEC-001: 命令注入漏洞 - 进程终止操作

**严重程度**: 高危
**影响范围**: `lib/services/system/process_manager_service.dart`

**问题描述**:
进程终止功能直接使用用户提供的进程 ID 构建 PowerShell 命令，存在命令注入风险。

**问题代码** (第 53-65 行):
```dart
Future<bool> terminateProcess(int pid, bool force) async {
  final forceArg = force ? '-Force' : '';
  final result = await Process.run(
    'powershell.exe',
    [
      '-Command',
      'Stop-Process -Id $pid $forceArg -ErrorAction SilentlyContinue'
    ],
    runInShell: true,  // 危险: 启用 shell 执行
  );
```

**风险分析**:
- 虽然 `pid` 是整数类型，但攻击者可能通过其他途径传入恶意值
- `runInShell: true` 使命令通过系统 shell 执行，增加了攻击面
- PowerShell 命令中的字符串插值可能包含恶意字符

**修复建议**:
```dart
Future<bool> terminateProcess(int pid, bool force) async {
  // 验证 PID 范围
  if (pid <= 0 || pid > 65535) {
    throw ArgumentError('Invalid process ID: $pid');
  }

  final args = force
      ? ['-Command', 'Stop-Process', '-Id', pid.toString(), '-Force', '-ErrorAction', 'SilentlyContinue']
      : ['-Command', 'Stop-Process', '-Id', pid.toString(), '-ErrorAction', 'SilentlyContinue'];

  final result = await Process.run(
    'powershell.exe',
    args,
    runInShell: false,  // 禁用 shell 执行
  );
}
```

---

### SEC-002: 命令注入漏洞 - 进程优先级设置

**严重程度**: 高危
**影响范围**: `lib/services/system/process_manager_service.dart`

**问题代码** (第 93-111 行):
```dart
Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
  final priorityMap = {
    ProcessPriority.idle: 'Idle',
    ProcessPriority.belowNormal: 'BelowNormal',
    ProcessPriority.normal: 'Normal',
    ProcessPriority.aboveNormal: 'AboveNormal',
    ProcessPriority.high: 'High',
    ProcessPriority.realTime: 'RealTime',
  };
  final priorityStr = priorityMap[priority] ?? 'Normal';
  final result = await Process.run(
    'powershell.exe',
    [
      '-Command',
      'Set-ProcessPriority -Id $pid -Priority $priorityStr -ErrorAction SilentlyContinue'
    ],
    runInShell: true,
  );
```

**风险分析**:
- 同样的命令注入风险
- `realTime` 优先级可能影响系统稳定性

**修复建议**:
使用参数数组形式传递命令，避免字符串插值：
```dart
final result = await Process.run(
  'powershell.exe',
  ['-Command', 'Set-ProcessPriority', '-Id', pid.toString(), '-Priority', priorityStr, '-ErrorAction', 'SilentlyContinue'],
  runInShell: false,
);
```

---

### SEC-003: 命令注入漏洞 - 内存清理服务

**严重程度**: 高危
**影响范围**: `lib/services/memory/memory_cleanup_service.dart`

**问题代码** (第 40-86 行):
```dart
// Deep level cleanup 直接修改系统页面文件设置
await Process.run(
  'wmic',
  ['pagefile', 'set', 'InitialSize=0,MaximumSize=0'],
  runInShell: true,
);

// 优化虚拟内存
await Process.run(
  'wmic',
  ['pagefile', 'set', 'InitialSize=1024,MaximumSize=4096'],
  runInShell: true,
);

// 修改注册表禁用分页
await Process.run(
  'reg',
  ['add', registryPath, '/v', 'DisablePagingExecutive', '/t', 'REG_DWORD', '/d', '1', '/f'],
  runInShell: true,
);
```

**风险分析**:
- WMIC 命令参数格式不正确 (`pagefile set InitialSize=0,MaximumSize=0` 应为分开的参数)
- `runInShell: true` 增加了命令注入风险
- 这些系统级修改需要管理员权限，不当使用可能导致系统不稳定

**修复建议**:
```dart
// 正确使用 WMIC 参数格式
await Process.run(
  'wmic',
  ['pagefileset', 'where', 'name="C:\\\\pagefile.sys"', 'set', 'InitialSize=1024', 'MaximumSize=4096'],
  runInShell: false,
);

// 使用参数数组形式执行 reg 命令
await Process.run(
  'reg',
  [
    'add',
    r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management',
    '/v',
    'DisablePagingExecutive',
    '/t',
    'REG_DWORD',
    '/d',
    '1',
    '/f'
  ],
  runInShell: false,
);
```

---

### SEC-004: 命令注入漏洞 - 启动项管理服务

**严重程度**: 高危
**影响范围**: `lib/services/system/startup_manager_service.dart`

**问题代码** (第 160-166 行):
```dart
final shell = Shell();
final result = await shell.run(
  'reg add "$registryKey" /v "$valueName" /t REG_SZ /d "$fullCommand" /f'
);
```

**风险分析**:
- `Shell().run()` 默认通过 shell 执行命令
- 变量直接拼接到命令字符串中
- 虽然代码注释声称"使用数组参数避免命令注入"，但实际实现使用了字符串拼接

**修复建议**:
```dart
// 使用 Process.run 而非 Shell.run
final result = await Process.run(
  'reg',
  [
    'add',
    registryKey,
    '/v',
    valueName,
    '/t',
    'REG_SZ',
    '/d',
    fullCommand,
    '/f'
  ],
  runInShell: false,
);
```

---

## 中危漏洞

### SEC-005: 缺少进程 ID 验证

**严重程度**: 中危
**影响范围**: 多处服务文件

**问题描述**:
所有接受进程 ID 的方法都没有验证 PID 的有效性和范围。

**问题代码**:
```dart
// process_manager_service.dart
Future<bool> terminateProcess(int pid, bool force) async {
  // 没有验证 pid 是否在有效范围内
  final result = await Process.run('powershell.exe', [...], runInShell: true);
}

Future<bool> suspendProcess(int pid) async {
  // 没有验证 pid
}

Future<bool> resumeProcess(int pid) async {
  // 没有验证 pid
}
```

**风险分析**:
- 负数或非常大的 PID 可能导致意外行为
- 特殊值如 0、1 可能影响系统关键进程

**修复建议**:
```dart
Future<bool> terminateProcess(int pid, bool force) async {
  // 验证 PID: Windows PID 范围通常是 4-65535
  if (pid < 4 || pid > 65535) {
    throw ArgumentError.value(pid, 'pid', 'PID must be between 4 and 65535');
  }

  // 检查是否为系统关键进程
  final criticalPids = {0, 1, 4}; // System, smss.exe, csrss.exe
  if (criticalPids.contains(pid)) {
    throw ArgumentError('Cannot terminate system critical process');
  }

  // ... 继续执行
}
```

---

### SEC-006: 缺少文件路径验证

**严重程度**: 中危
**影响范围**: `lib/services/file/c_drive_cleaner_service.dart`

**问题代码** (第 140-157 行):
```dart
if (options.cleanTempFiles && options.tempFiles.isNotEmpty) {
  for (final file in options.tempFiles) {
    try {
      final fileObj = File(file.path);
      if (fileObj.existsSync()) {
        final fileStat = await fileObj.stat();
        await fileObj.delete();  // 直接删除，没有路径验证
        totalFilesCleaned++;
        totalFreedSpace += fileStat.size;
      }
    } catch (e) {
      errors.add('Failed to delete ${file.path}: $e');
    }
  }
}
```

**风险分析**:
- 没有验证文件路径是否在允许的目录范围内
- 缺少路径遍历攻击防护 (`../` 等)
- 可能误删系统关键文件

**修复建议**:
```dart
import 'dart:path' as path;

Future<bool> _isPathSafe(String filePath, List<String> allowedDirs) async {
  final normalizedPath = path.normalize(path.absolute(filePath));

  for (final dir in allowedDirs) {
    final normalizedDir = path.normalize(path.absolute(dir));
    if (normalizedPath.startsWith(normalizedDir)) {
      return true;
    }
  }
  return false;
}

// 在删除文件前验证
if (options.cleanTempFiles && options.tempFiles.isNotEmpty) {
  for (final file in options.tempFiles) {
    // 验证路径安全性
    final isSafe = await _isPathSafe(file.path, [
      r'C:\Windows\Temp',
      r'C:\Users\$USER\AppData\Local\Temp',
      // 添加其他允许的目录
    ]);

    if (!isSafe) {
      errors.add('Path not allowed: ${file.path}');
      continue;
    }

    // ... 继续删除
  }
}
```

---

### SEC-007: 日志导出缺少路径验证

**严重程度**: 中危
**影响范围**: `lib/modules/log_manager.dart`

**问题代码** (第 202-215 行):
```dart
Future<File?> exportLogs(String path) async {
  try {
    final file = File(path);  // 没有验证路径
    final buffer = StringBuffer();
    for (final entry in _logEntries) {
      buffer.writeln(jsonEncode(entry.toJson()));
    }
    await file.writeAsString(buffer.toString());
    return file;
  } catch (e) {
    await logError('Failed to export logs: $e', 'LogManager');
    return null;
  }
}
```

**风险分析**:
- 路径遍历攻击风险
- 可能写入敏感目录

**修复建议**:
```dart
Future<File?> exportLogs(String path) async {
  try {
    // 验证路径不包含路径遍历字符
    if (path.contains('..') || path.contains('~')) {
      throw ArgumentError('Invalid path: path traversal not allowed');
    }

    // 验证文件扩展名
    if (!path.endsWith('.log') && !path.endsWith('.json')) {
      throw ArgumentError('Invalid file extension');
    }

    final file = File(path);
    // ... 继续
  } catch (e) {
    await logError('Failed to export logs: $e', 'LogManager');
    return null;
  }
}
```

---

## 低危漏洞

### SEC-008: LogManager 单例误用

**严重程度**: 低危
**影响范围**: `lib/main.dart`

**问题代码** (第 94-100, 110-114 行):
```dart
Future<void> _initializeApp() async {
  try {
    final logManager = LogManager();  // 创建新实例而非获取单例
    await logManager.logInfo('Main screen initialized', 'MainScreen');
  } catch (e, stackTrace) {
    final logManager = LogManager();  // 再次创建新实例
    await logManager.logError('Main screen initialization failed: $e', 'MainScreen', stackTrace);
  }
}

@override
void dispose() {
  final logManager = LogManager();  // 又创建新实例
  logManager.dispose();
  super.dispose();
}
```

**风险分析**:
- `LogManager()` 工厂构造函数会返回同一个单例，但代码意图不清晰
- 多次调用 `dispose()` 可能导致状态不一致
- 日志条目可能在不同实例间丢失

**修复建议**:
```dart
// 保持单例访问方式一致
class _MainScreenState extends State<MainScreen> {
  final LogManager _logManager = LogManager();  // 在类级别声明

  Future<void> _initializeApp() async {
    try {
      await _logManager.logInfo('Main screen initialized', 'MainScreen');
    } catch (e, stackTrace) {
      await _logManager.logError('Main screen initialization failed: $e', 'MainScreen', stackTrace);
    }
  }

  @override
  void dispose() {
    // 不在这里 dispose，让应用级别管理
    super.dispose();
  }
}
```

---

### SEC-009: 错误信息泄露系统细节

**严重程度**: 低危
**影响范围**: 多个服务文件

**问题代码**:
```dart
// services/system/process_manager_service.dart
throw CustomError(
  type: ErrorType.systemApi,
  message: '终止进程失败',
  details: '无法终止进程 $pid',
  originalError: e,
  location: 'ProcessManagerService.terminateProcess',
  solution: '请检查进程ID是否正确',
);
```

**风险分析**:
- 错误详情可能包含敏感系统信息
- 堆栈跟踪可能暴露内部实现细节

**修复建议**:
```dart
throw CustomError(
  type: ErrorType.systemApi,
  message: '终止进程失败',
  details: '无法终止指定的进程',  // 不暴露 PID
  originalError: e,
  location: 'ProcessManagerService.terminateProcess',
  solution: '请重试或联系管理员',
  // 在生产环境中不记录原始错误
);
```

---

### SEC-010: 缺少命令超时处理

**严重程度**: 低危
**影响范围**: 多个执行系统命令的地方

**问题描述**:
系统命令执行没有设置超时，可能导致应用挂起。

**修复建议**:
```dart
Future<ProcessResult> runWithTimeout(
  String executable,
  List<String> arguments, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final result = await Process.run(executable, arguments).timeout(
    timeout,
    onTimeout: () {
      throw TimeoutException(
        'Command timed out after ${timeout.inSeconds} seconds',
        timeout,
      );
    },
  );
  return result;
}
```

---

## 未来攻击面评估（v1.8.14 复审新增）

随着项目向 **AI 优化建议、远程监控、插件机制、跨平台** 方向演进（见 `docs/ROADMAP.md`），需在现有 10 项漏洞修复基线之上，提前识别新增风险：

### A. 插件机制（R-10）
- **风险**：第三方插件若以动态加载形式执行，可能引入任意代码执行（RCE）。
- **建议**：插件仅允许声明式 spec（OpenSpec 形式），禁止运行时 `dart:mirrors`/`eval`；插件权限由宿主白名单控制，遵循最小权限。

### B. 远程监控（R-06）
- **风险**：同局域网多机数据汇总引入中间人（MITM）与未授权访问。
- **建议**：节点间通信强制 mTLS 或预共享密钥；默认仅监听回环/指定网段；传输内容不携带凭据。

### C. AI 优化建议（R-05）
- **风险**：本地规则引擎若读取系统敏感遥测，存在信息泄露面；建议模型若接入外部 API 则违反本地优先原则。
- **建议**：AI 仅基于本地遥测与规则库，不向外部发送任何系统数据；建议输出需经用户显式确认方可执行。

### D. 跨平台（R-11）
- **风险**：Linux/macOS 下进程/服务管理 API 与 Windows 差异巨大，直接复用 PowerShell 路径会导致命令注入面转移。
- **建议**：抽象出平台无关的 `SystemCommandPort`，各平台实现内部强制参数数组 + `runInShell:false`，复用本报告 SEC-001~004 的修复范式。

### E. 自动更新通道（R-09）
- **风险**：未签名或降级攻击可能导致恶意二进制落地。
- **建议**：更新包强制代码签名校验 + 版本单调递增（防降级）；签名公钥固化为应用内常量。

---

## 安全最佳实践建议

### 1. 命令执行安全

```dart
// 最佳实践: 始终使用数组参数形式，禁用 shell 执行
await Process.run(
  'command',
  ['arg1', 'arg2', 'arg3'],
  runInShell: false,  // 始终禁用 shell
);
```

### 2. 输入验证

```dart
// 验证数值范围
int validatePid(int pid) {
  if (pid < 4 || pid > 65535) {
    throw ArgumentError('Invalid PID range');
  }
  return pid;
}

// 验证路径安全
bool isPathSafe(String path) {
  final normalized = path.normalize(path.absolute(path));
  return !normalized.contains('..') &&
         !normalized.startsWith('\\') &&
         !normalized.startsWith('/');
}
```

### 3. 最小权限原则

```dart
// 使用标准用户权限执行命令，避免管理员权限
Process.start(
  'command',
  args,
  mode: ProcessStartMode.normal,  // 不使用 elevated 模式
);
```

### 4. 日志安全

```dart
// 不记录敏感信息
void logSanitized(String message, String tag) {
  // 移除可能的敏感模式
  final sanitized = message.replaceAll(RegExp(r'password=\w+'), 'password=***');
  _log(sanitized, tag);
}
```

---

## 优先级修复计划

| 优先级 | 漏洞 ID | 修复时间 |
|--------|---------|----------|
| P1 | SEC-001, SEC-002 | 立即 (1-2天) |
| P1 | SEC-003, SEC-004 | 立即 (1-2天) |
| P2 | SEC-005, SEC-006 | 本周 |
| P3 | SEC-007, SEC-008 | 下周 |
| P3 | SEC-009, SEC-010 | 下周 |

---

## 总结

SysMaster-Pro 项目在系统级操作方面存在多个命令注入风险。这些漏洞需要优先修复，因为该应用设计用于管理系统进程和服务，攻击者可能利用这些漏洞执行恶意命令。

建议采取以下行动:
1. **立即修复** SEC-001 到 SEC-004 的命令注入漏洞
2. 建立代码审查流程，防止类似问题再次引入
3. 添加自动化安全测试，检测命令注入模式
4. 考虑使用更安全的 API 替代直接命令执行

---

*报告生成时间: 2026-08-20（复审） / 2026-06-18（初版）*
*审查工具: 手动代码审查 + 安全最佳实践分析 + 未来发展威胁建模*
