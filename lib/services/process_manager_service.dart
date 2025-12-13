// 文件名: process_manager_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-01
// 作者: Sut
// 描述: 进程管理服务，用于获取和管理系统进程
import '../models/process_info.dart';
import '../modules/log_manager.dart';
import '../utils/custom_error.dart';
// 进程管理服务，用于获取和管理系统进程
// 实现了单例模式，提供进程列表获取、终止、优先级调整等功能
class ProcessManagerService {
  static final ProcessManagerService _instance =
      ProcessManagerService._internal();
  // 工厂构造函数，返回单例实例
  factory ProcessManagerService() {
    return _instance;
  }
  // 私有构造函数
  ProcessManagerService._internal();
  // 获取系统进程列表
  // 返回当前系统所有进程的基本信息
  Future<List<ProcessInfo>> getProcesses() async {
    try {
      // 使用 ffi 调用 Windows Toolhelp32 系列 API 获取真实进程列表
      final kernel32 = DynamicLibrary.open('kernel32.dll');

      // 定义 CreateToolhelp32Snapshot
      final createSnapshot = kernel32.lookupFunction<
          IntPtr Function(Uint32 dwFlags, Uint32 th32ProcessID),
          int Function(int dwFlags, int th32ProcessID)>('CreateToolhelp32Snapshot');

      // 定义 Process32First / Process32Next
      final process32First = kernel32.lookupFunction<
          Bool Function(IntPtr hSnapshot, Pointer<PROCESSENTRY32> lppe),
          bool Function(int hSnapshot, Pointer<PROCESSENTRY32> lppe)>('Process32First');

      final process32Next = kernel32.lookupFunction<
          Bool Function(IntPtr hSnapshot, Pointer<PROCESSENTRY32> lppe),
          bool Function(int hSnapshot, Pointer<PROCESSENTRY32> lppe)>('Process32Next');

      // 定义 CloseHandle
      final closeHandle = kernel32.lookupFunction<
          Bool Function(IntPtr hObject),
          bool Function(int hObject)>('CloseHandle');

      // 定义 PROCESSENTRY32 结构体
      final class PROCESSENTRY32 extends Struct {
        @Uint32()
        external int dwSize;
        @Uint32()
        external int cntUsage;
        @Uint32()
        external int th32ProcessID;
        @Uint32()
        external int th32DefaultHeapID;
        @Uint32()
        external int th32ModuleID;
        @Uint32()
        external int cntThreads;
        @Uint32()
        external int th32ParentProcessID;
        @Int32()
        external int pcPriClassBase;
        @Uint32()
        external int dwFlags;
        @Array(260)
        external Array<Uint8> szExeFile;
      }

      const TH32CS_SNAPPROCESS = 0x00000002;
      const MAX_PATH = 260;

      final hSnapshot = createSnapshot(TH32CS_SNAPPROCESS, 0);
      if (hSnapshot == -1) {
        throw Exception('CreateToolhelp32Snapshot 失败');
      }

      final pe32 = calloc<PROCESSENTRY32>();
      pe32.ref.dwSize = sizeOf<PROCESSENTRY32>();

      final List<ProcessInfo> processes = [];

      if (process32First(hSnapshot, pe32)) {
        do {
          final exeName = pe32.ref.szExeFile
              .toList()
              .takeWhile((c) => c != 0)
              .map((c) => String.fromCharCode(c))
              .join();
          processes.add(ProcessInfo(
            pid: pe32.ref.th32ProcessID,
            name: exeName,
            path: '', // Toolhelp32 不直接提供完整路径，可再调用 OpenProcess + QueryFullProcessImageName
            cpuUsage: 0.0, // 需额外调用性能计数器或 NtQuerySystemInformation 获取
            memoryUsage: 0, // 同上
            priority: ProcessPriority.normal, // 可再调用 GetPriorityClass
            status: ProcessStatus.running,
            startTime: DateTime.now(), // 需额外调用 GetProcessTimes
            username: '', // 需 OpenProcess + OpenProcessToken + GetTokenInformation
            description: '',
          ));
        } while (process32Next(hSnapshot, pe32));
      }

      calloc.free(pe32);
      closeHandle(hSnapshot);

      return processes;
      await Future.delayed(const Duration(milliseconds: 500));
      return [
        ProcessInfo(
          pid: 1,
          name: 'System',
          path: 'C:\\Windows\\System32\\ntoskrnl.exe',
          cpuUsage: 0.5,
          memoryUsage: 1024 * 1024 * 100, // 100MB
          priority: ProcessPriority.realtime,
          status: ProcessStatus.running,
          startTime: DateTime.now().subtract(const Duration(hours: 2)),
          username: 'SYSTEM',
          description: 'Windows NT Kernel System',
        ),
        ProcessInfo(
          pid: 4,
          name: 'System Idle Process',
          path: '',
          cpuUsage: 95.2,
          memoryUsage: 0,
          priority: ProcessPriority.idle,
          status: ProcessStatus.running,
          startTime: DateTime.now().subtract(const Duration(hours: 2)),
          username: 'SYSTEM',
          description: 'Windows Idle Process',
        ),
        ProcessInfo(
          pid: 1234,
          name: 'explorer.exe',
          path: 'C:\\Windows\\explorer.exe',
          cpuUsage: 2.3,
          memoryUsage: 1024 * 1024 * 150, // 150MB
          priority: ProcessPriority.normal,
          status: ProcessStatus.running,
          startTime: DateTime.now().subtract(const Duration(hours: 2)),
          username: 'User',
          description: 'Windows Explorer',
        ),
        ProcessInfo(
          pid: 5678,
          name: 'chrome.exe',
          path: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
          cpuUsage: 8.7,
          memoryUsage: 1024 * 1024 * 500, // 500MB
          priority: ProcessPriority.normal,
          status: ProcessStatus.running,
          startTime: DateTime.now().subtract(const Duration(minutes: 30)),
          username: 'User',
          description: 'Google Chrome',
        ),
      ];
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('获取进程列表失败: $e', 'ProcessManagerService');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '获取进程列表失败',
        details: '无法获取系统进程信息',
        originalError: e,
        location: 'ProcessManagerService.getProcesses',
        solution: '请检查系统API调用权限',
      );
    }
  }
  // 终止进程
  // [pid] 要终止的进程ID
  // [force] 是否强制终止
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      // TODO: 实现Windows API调用终止进程
      await Future.delayed(const Duration(milliseconds: 200));
      final logManager = LogManager();
      await logManager.logInfo(
          '终止进程: $pid, 强制: $force', 'ProcessManagerService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('终止进程失败: $e', 'ProcessManagerService');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '终止进程失败',
        details: '无法终止进程 $pid',
        originalError: e,
        location: 'ProcessManagerService.terminateProcess',
        solution: '请检查进程ID是否正确或是否有足够权限',
      );
    }
  }
  // 设置进程优先级
  // [pid] 要设置的进程ID
  // [priority] 新的优先级
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    try {
      // TODO: 实现Windows API调用设置进程优先级
      await Future.delayed(const Duration(milliseconds: 100));
      final logManager = LogManager();
      await logManager.logInfo(
          '设置进程优先级: $pid, 优先级: $priority', 'ProcessManagerService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('设置进程优先级失败: $e', 'ProcessManagerService');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '设置进程优先级失败',
        details: '无法设置进程 $pid 的优先级',
        originalError: e,
        location: 'ProcessManagerService.setProcessPriority',
        solution: '请检查进程ID是否正确或是否有足够权限',
      );
    }
  }
  // 暂停进程
  // [pid] 要暂停的进程ID
  Future<bool> suspendProcess(int pid) async {
    try {
      // TODO: 实现Windows API调用暂停进程
      await Future.delayed(const Duration(milliseconds: 100));
      final logManager = LogManager();
      await logManager.logInfo('暂停进程: $pid', 'ProcessManagerService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('暂停进程失败: $e', 'ProcessManagerService');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '暂停进程失败',
        details: '无法暂停进程 $pid',
        originalError: e,
        location: 'ProcessManagerService.suspendProcess',
        solution: '请检查进程ID是否正确或是否有足够权限',
      );
    }
  }
  // 恢复进程
  // [pid] 要恢复的进程ID
  Future<bool> resumeProcess(int pid) async {
    try {
      // TODO: 实现Windows API调用恢复进程
      await Future.delayed(const Duration(milliseconds: 100));
      final logManager = LogManager();
      await logManager.logInfo('恢复进程: $pid', 'ProcessManagerService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('恢复进程失败: $e', 'ProcessManagerService');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '恢复进程失败',
        details: '无法恢复进程 $pid',
        originalError: e,
        location: 'ProcessManagerService.resumeProcess',
        solution: '请检查进程ID是否正确或是否有足够权限',
      );
    }
  }
  // 获取进程详细信息
  // [pid] 要获取详细信息的进程ID
  Future<ProcessDetail> getProcessDetail(int pid) async {
    // TODO: 实现Windows API调用获取真实进程详细信息
    await Future.delayed(const Duration(milliseconds: 300));
    // 返回模拟的进程详细信息
    final processInfo = ProcessInfo(
      pid: pid,
      name: 'explorer.exe',
      path: 'C:\\Windows\\explorer.exe',
      cpuUsage: 2.3,
      memoryUsage: 1024 * 1024 * 150, // 150MB
      priority: ProcessPriority.normal,
      status: ProcessStatus.running,
      startTime: DateTime.now().subtract(const Duration(hours: 2)),
      username: 'User',
      description: 'Windows Explorer',
    );
    return ProcessDetail(
      basicInfo: processInfo,
      detailedInfo: {
        'threadCount': 25,
        'handleCount': 1500,
        'gpuUsage': 0.5,
        'networkConnections': 3,
        'diskReadBytes': 1024 * 1024 * 100, // 100MB
        'diskWriteBytes': 1024 * 1024 * 50, // 50MB
      },
    );
  }
}
