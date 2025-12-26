// 文件名: process_manager_provider.dart
// 版本: 1.0.8
// 更新日期: 2025-12-01
// 作者: Sut
// 描述: 进程管理器状态管理
import 'package:flutter/foundation.dart';
import '../models/process_info.dart';
import '../services/process_manager_service.dart';

//
class ProcessManagerProvider extends ChangeNotifier {
  final ProcessManagerService _service = ProcessManagerService();
  //
  List<ProcessInfo> _processes = [];
  //
  List<ProcessInfo> _filteredProcesses = [];
  bool _isLoading = false;
  //
  String? _errorMessage;
  String _searchKeyword = '';
  //
  ProcessSortType _sortType = ProcessSortType.cpuUsage;
  //
  bool _isAscending = false;
  //
  ProcessResourceStats? _resourceStats;
  //
  List<ProcessInfo> get processes => _filteredProcesses;
  bool get isLoading => _isLoading;
  //
  String get errorMessage => _errorMessage ?? '';
  String get searchKeyword => _searchKeyword;
  //
  ProcessSortType get sortType => _sortType;
  //
  bool get isAscending => _isAscending;
  //
  ProcessResourceStats? get resourceStats => _resourceStats;
  //
  Future<void> loadProcesses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _processes = await _service.getProcesses();
      _updateFilteredProcesses();
      _calculateResourceStats();
    } catch (e) {
      _errorMessage = ': $e';
      _processes = [];
      _filteredProcesses = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchKeyword(String keyword) {
    _searchKeyword = keyword;
    _updateFilteredProcesses();
    notifyListeners();
  }

  //
  void setSortType(ProcessSortType sortType) {
    if (_sortType == sortType) {
      _isAscending = !_isAscending;
    } else {
      _sortType = sortType;
      _isAscending = false;
    }
    _updateFilteredProcesses();
    notifyListeners();
  }

  //
  void _updateFilteredProcesses() {
    _filteredProcesses = _processes.where((process) {
      final matchesSearch = _searchKeyword.isEmpty ||
          process.name.toLowerCase().contains(_searchKeyword.toLowerCase()) ||
          process.username
              .toLowerCase()
              .contains(_searchKeyword.toLowerCase()) ||
          process.description
              .toLowerCase()
              .contains(_searchKeyword.toLowerCase());
      return matchesSearch;
    }).toList();
    _sortProcesses();
  }

  //
  void _sortProcesses() {
    _filteredProcesses.sort((a, b) {
      int comparison = 0;
      switch (_sortType) {
        case ProcessSortType.pid:
          comparison = a.pid.compareTo(b.pid);
          break;
        case ProcessSortType.name:
          comparison = a.name.compareTo(b.name);
          break;
        case ProcessSortType.cpuUsage:
          comparison = a.cpuUsage.compareTo(b.cpuUsage);
          break;
        case ProcessSortType.memoryUsage:
          comparison = a.memoryUsage.compareTo(b.memoryUsage);
          break;
        case ProcessSortType.startTime:
          comparison = a.startTime.compareTo(b.startTime);
          break;
      }
      return _isAscending ? comparison : -comparison;
    });
  }

  //
  void _calculateResourceStats() {
    final totalProcesses = _processes.length;
    final runningProcesses =
        _processes.where((p) => p.status == ProcessStatus.running).length;
    final totalCpuUsage = _processes.fold(0.0, (sum, p) => sum + p.cpuUsage);
    final totalMemoryUsage =
        _processes.fold(0, (sum, p) => sum + p.memoryUsage);
    const totalMemory = 16 * 1024 * 1024 * 1024; // 16GB
    const availableMemory = 8 * 1024 * 1024 * 1024; // 8GB
    _resourceStats = ProcessResourceStats(
      totalProcesses: totalProcesses,
      runningProcesses: runningProcesses,
      totalCpuUsage: totalCpuUsage,
      totalMemoryUsage: totalMemoryUsage,
      availableMemory: availableMemory,
      totalMemory: totalMemory,
    );
  }

  //
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      final result = await _service.terminateProcess(pid, force);
      if (result) {
        await loadProcesses(); //
      }
      return result;
    } catch (e) {
      _errorMessage = ': $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    try {
      final result = await _service.setProcessPriority(pid, priority);
      if (result) {
        await loadProcesses(); //
      }
      return result;
    } catch (e) {
      _errorMessage = '设置进程优先级失败: $e';
      notifyListeners();
      return false;
    }
  }

  //
  Future<bool> suspendProcess(int pid) async {
    try {
      final result = await _service.suspendProcess(pid);
      if (result) {
        await loadProcesses(); //
      }
      return result;
    } catch (e) {
      _errorMessage = ': $e';
      notifyListeners();
      return false;
    }
  }

  //
  Future<bool> resumeProcess(int pid) async {
    try {
      final result = await _service.resumeProcess(pid);
      if (result) {
        await loadProcesses(); //
      }
      return result;
    } catch (e) {
      _errorMessage = ': $e';
      notifyListeners();
      return false;
    }
  }

  //
  Future<void> refreshProcesses() async {
    await loadProcesses();
  }
}

//
enum ProcessSortType {
  pid, // 进程ID
  name, // 进程名称
  cpuUsage, // CPU使用率
  memoryUsage, // 内存使用率
  startTime, // 启动时间
}
