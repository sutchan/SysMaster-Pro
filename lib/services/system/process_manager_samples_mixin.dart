// part of process_manager_service.dart —— 进程列表样本数据（拆分自 process_manager_listing_mixin）。
part of 'process_manager_service.dart';

/// 生成与 [ProcessInfo] 模型对齐的模拟样本数据。
///
/// 仅用于非 Windows 环境或真实采集失败时的 UI 联调。
/// 抽离为库级私有顶层函数，使 listing mixin 文件降至 200 行以内。
List<ProcessInfo> _sampleProcesses() {
  final now = DateTime.now();
  return [
    ProcessInfo(
      pid: 1024,
      name: 'System Idle Process',
      path: 'C:\\Windows\\System32\\',
      cpuUsage: 0.0,
      memoryUsage: 8 * 1024,
      priority: ProcessPriority.idle,
      status: ProcessStatus.running,
      startTime: now.subtract(const Duration(days: 3)),
      username: 'SYSTEM',
      description: '系统空闲进程',
    ),
    ProcessInfo(
      pid: 2048,
      name: 'explorer.exe',
      path: 'C:\\Windows\\explorer.exe',
      cpuUsage: 2.4,
      memoryUsage: 156 * 1024,
      priority: ProcessPriority.normal,
      status: ProcessStatus.running,
      startTime: now.subtract(const Duration(hours: 5)),
      username: 'DESKTOP\\user',
      description: 'Windows 资源管理器',
    ),
    ProcessInfo(
      pid: 3360,
      name: 'chrome.exe',
      path: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
      cpuUsage: 18.7,
      memoryUsage: 1024 * 1024,
      priority: ProcessPriority.normal,
      status: ProcessStatus.running,
      startTime: now.subtract(const Duration(hours: 2)),
      username: 'DESKTOP\\user',
      description: 'Google Chrome 浏览器',
    ),
    ProcessInfo(
      pid: 4188,
      name: 'flutter_tools',
      path: 'C:\\tools\\flutter\\bin\\flutter_tools.snapshot',
      cpuUsage: 6.1,
      memoryUsage: 512 * 1024,
      priority: ProcessPriority.belowNormal,
      status: ProcessStatus.running,
      startTime: now.subtract(const Duration(minutes: 40)),
      username: 'DESKTOP\\user',
      description: 'Flutter 构建工具',
    ),
    ProcessInfo(
      pid: 5520,
      name: 'dwm.exe',
      path: 'C:\\Windows\\System32\\dwm.exe',
      cpuUsage: 1.2,
      memoryUsage: 96 * 1024,
      priority: ProcessPriority.high,
      status: ProcessStatus.running,
      startTime: now.subtract(const Duration(days: 3)),
      username: 'DWM-1',
      description: '桌面窗口管理器',
    ),
    ProcessInfo(
      pid: 6701,
      name: 'notepad.exe',
      path: 'C:\\Windows\\System32\\notepad.exe',
      cpuUsage: 0.0,
      memoryUsage: 12 * 1024,
      priority: ProcessPriority.normal,
      status: ProcessStatus.notResponding,
      startTime: now.subtract(const Duration(minutes: 15)),
      username: 'DESKTOP\\user',
      description: '记事本（未响应）',
    ),
    ProcessInfo(
      pid: 7804,
      name: 'powershell.exe',
      path: 'C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe',
      cpuUsage: 3.3,
      memoryUsage: 64 * 1024,
      priority: ProcessPriority.normal,
      status: ProcessStatus.suspended,
      startTime: now.subtract(const Duration(minutes: 8)),
      username: 'DESKTOP\\user',
      description: 'PowerShell 控制台',
    ),
  ];
}
