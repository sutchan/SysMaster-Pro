// 文件名: process_manager_provider.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 进程管理状态管理，使用Provider模式管理进程监控页面的状态

import 'package:flutter/foundation.dart';
import '../models/process_info.dart';
import '../services/process_manager_service.dart';

/// 进程管理状态管理类
class ProcessManagerProvider extends ChangeNotifier {
  final ProcessManagerService _service = ProcessManagerService();
  
  /// 进程列表
  List<ProcessInfo> _processes = [];
  
  /// 过滤后的进程列表
  List<ProcessInfo> _filteredProcesses = [];
  
  /// 加载状态
  bool _isLoading = false;
  
  /// 错误信息
  String? _errorMessage;
  
  /// 搜索关键词
  String _searchKeyword = '';
  
  /// 排序方式
  ProcessSortType _sortType = ProcessSortType.cpuUsage;
  
  /// 排序方向
  bool _isAscending = false;
  
  /// 进程资源统计
  ProcessResourceStats? _resourceStats;
  
  /// 获取进程列表
  List<ProcessInfo> get processes => _filteredProcesses;
  
  /// 获取加载状态
  bool get isLoading => _isLoading;
  
  /// 获取错误信息
  String? get errorMessage => _errorMessage;
  
  /// 获取搜索关键词
  String get searchKeyword => _searchKeyword;
  
  /// 获取排序方式
  ProcessSortType get sortType => _sortType;
  
  /// 获取排序方向
  bool get isAscending => _isAscending;
  
  /// 获取进程资源统计
  ProcessResourceStats? get resourceStats => _resourceStats;
  
  /// 加载进程列表
  Future<void> loadProcesses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _processes = await _service.getProcesses();
      _updateFilteredProcesses();
      _calculateResourceStats();
    } catch (e) {
      _errorMessage = '加载进程列表失败: $e';
      _processes = [];
      _filteredProcesses = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// 设置搜索关键词
  void setSearchKeyword(String keyword) {
    _searchKeyword = keyword;
    _updateFilteredProcesses();
    notifyListeners();
  }
  
  /// 设置排序方式
  void setSortType(ProcessSortType sortType) {
    if (_sortType == sortType) {
      // 如果点击相同的排序方式，则切换排序方向
      _isAscending = !_isAscending;
    } else {
      _sortType = sortType;
      _isAscending = false;
    }
    _updateFilteredProcesses();
    notifyListeners();
  }
  
  /// 更新过滤后的进程列表
  void _updateFilteredProcesses() {
    _filteredProcesses = _processes.where((process) {
      final matchesSearch = _searchKeyword.isEmpty ||
          process.name.toLowerCase().contains(_searchKeyword.toLowerCase()) ||
          process.username.toLowerCase().contains(_searchKeyword.toLowerCase()) ||
          process.description.toLowerCase().contains(_searchKeyword.toLowerCase());
      return matchesSearch;
    }).toList();
    
    _sortProcesses();
  }
  
  /// 排序进程列表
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
  
  /// 计算进程资源统计
  void _calculateResourceStats() {
    final totalProcesses = _processes.length;
    final runningProcesses = _processes.where((p) => p.status == ProcessStatus.running).length;
    final totalCpuUsage = _processes.fold(0.0, (sum, p) => sum + p.cpuUsage);
    final totalMemoryUsage = _processes.fold(0, (sum, p) => sum + p.memoryUsage);
    
    // 这里使用模拟数据，实际实现需要获取系统内存信息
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
  
  /// 结束进程
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      final result = await _service.terminateProcess(pid, force);
      if (result) {
        await loadProcesses(); // 重新加载进程列表
      }
      return result;
    } catch (e) {
      _errorMessage = '结束进程失败: $e';
      notifyListeners();
      return false;
    }
  }
  
  /// 调整进程优先级
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    try {
      final result = await _service.setProcessPriority(pid, priority);
      if (result) {
        await loadProcesses(); // 重新加载进程列表
      }
      return result;
    } catch (e) {
      _errorMessage = '调整进程优先级失败: $e';
      notifyListeners();
      return false;
    }
  }
  
  /// 暂停进程
  Future<bool> suspendProcess(int pid) async {
    try {
      final result = await _service.suspendProcess(pid);
      if (result) {
        await loadProcesses(); // 重新加载进程列表
      }
      return result;
    } catch (e) {
      _errorMessage = '暂停进程失败: $e';
      notifyListeners();
      return false;
    }
  }
  
  /// 恢复进程
  Future<bool> resumeProcess(int pid) async {
    try {
      final result = await _service.resumeProcess(pid);
      if (result) {
        await loadProcesses(); // 重新加载进程列表
      }
      return result;
    } catch (e) {
      _errorMessage = '恢复进程失败: $e';
      notifyListeners();
      return false;
    }
  }
  
  /// 刷新进程列表
  Future<void> refreshProcesses() async {
    await loadProcesses();
  }
}

/// 进程排序类型枚举
enum ProcessSortType {
  pid,          // 按PID排序
  name,         // 按名称排序
  cpuUsage,     // 按CPU使用率排序
  memoryUsage,  // 按内存使用率排序
  startTime,    // 按启动时间排序
}


