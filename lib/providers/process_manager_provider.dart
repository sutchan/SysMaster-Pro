// lib/providers/process_manager_provider.dart v1.7.3
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/process_info.dart';
import '../services/system/process_manager_service.dart';
import '../services/system/process_analyzer_service.dart';
import '../modules/log_manager.dart';

// 进程管理器状态管理
class ProcessManagerProvider extends ChangeNotifier {
  final ProcessManagerService _service = ProcessManagerService();
  final ProcessAnalyzerService _analyzer = ProcessAnalyzerService.instance;
  final LogManager _logManager = LogManager();
  // 进程列表
  List<ProcessInfo> _processes = [];
  // 过滤后的进程列表
  List<ProcessInfo> _filteredProcesses = [];
  bool _isLoading = false;
  // 错误信息
  String? _errorMessage;
  String _searchKeyword = '';
  // 排序类型
  ProcessSortType _sortType = ProcessSortType.cpuUsage;
  // 是否升序
  bool _isAscending = false;
  // 资源统计
  ProcessResourceStats? _resourceStats;
  // 当前选中进程的详情（含风险评估，进程风险分析 Requirement）
  ProcessDetail? _processDetail;
  bool _isAnalyzing = false;

  // 获取进程列表
  List<ProcessInfo> get processes => _filteredProcesses;
  bool get isLoading => _isLoading;

  // 获取错误信息
  String get errorMessage => _errorMessage ?? '';
  String get searchKeyword => _searchKeyword;

  // 获取排序类型
  ProcessSortType get sortType => _sortType;

  // 获取排序方向
  bool get isAscending => _isAscending;

  // 获取资源统计
  ProcessResourceStats? get resourceStats => _resourceStats;

  // 获取当前选中进程详情（含风险评估）
  ProcessDetail? get processDetail => _processDetail;
  bool get isAnalyzing => _isAnalyzing;

  // 加载进程
  Future<void> loadProcesses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _processes = await _service.getProcesses();
      _updateFilteredProcesses();
      _calculateResourceStats();
    } catch (e, stackTrace) {
      _errorMessage = '加载进程失败';
      _processes = [];
      _filteredProcesses = [];
      unawaited(_logManager.logError(
        'loadProcesses failed',
        'ProcessManagerProvider',
        stackTrace,
      ));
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

  // 设置排序类型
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

  // 更新过滤后的进程列表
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

  // 排序进程（完整覆盖 ProcessSortType 所有成员）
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
        case ProcessSortType.priority:
          comparison = a.priority.index.compareTo(b.priority.index);
          break;
        case ProcessSortType.status:
          comparison = a.status.index.compareTo(b.status.index);
          break;
        case ProcessSortType.username:
          comparison = a.username.compareTo(b.username);
          break;
      }
      return _isAscending ? comparison : -comparison;
    });
  }

  // 计算资源统计
  void _calculateResourceStats() {
    final totalProcesses = _processes.length;
    final runningProcesses =
        _processes.where((p) => p.status == ProcessStatus.running).length;
    final totalCpuUsage = _processes.fold(0.0, (sum, p) => sum + p.cpuUsage);
    final totalMemoryUsage =
        _processes.fold(0, (sum, p) => sum + p.memoryUsage);
    // 不伪造固定的内存总量；当底层服务返回 0 时保持 0，避免误导用户
    _resourceStats = ProcessResourceStats(
      totalProcesses: totalProcesses,
      runningProcesses: runningProcesses,
      totalCpuUsage: totalCpuUsage,
      totalMemoryUsage: totalMemoryUsage,
      availableMemory: 0,
      totalMemory: 0,
    );
  }

  // 终止进程
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      final result = await _service.terminateProcess(pid, force);
      if (result) {
        await loadProcesses();
      }
      return result;
    } catch (e, stackTrace) {
      _errorMessage = '终止进程失败';
      unawaited(_logManager.logError(
        'terminateProcess failed',
        'ProcessManagerProvider',
        stackTrace,
      ));
      notifyListeners();
      return false;
    }
  }

  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    try {
      final result = await _service.setProcessPriority(pid, priority);
      if (result) {
        await loadProcesses();
      }
      return result;
    } catch (e, stackTrace) {
      _errorMessage = '设置进程优先级失败';
      unawaited(_logManager.logError(
        'setProcessPriority failed',
        'ProcessManagerProvider',
        stackTrace,
      ));
      notifyListeners();
      return false;
    }
  }

  // 暂停进程
  Future<bool> suspendProcess(int pid) async {
    try {
      final result = await _service.suspendProcess(pid);
      if (result) {
        await loadProcesses();
      }
      return result;
    } catch (e, stackTrace) {
      _errorMessage = '暂停进程失败';
      unawaited(_logManager.logError(
        'suspendProcess failed',
        'ProcessManagerProvider',
        stackTrace,
      ));
      notifyListeners();
      return false;
    }
  }

  // 恢复进程
  Future<bool> resumeProcess(int pid) async {
    try {
      final result = await _service.resumeProcess(pid);
      if (result) {
        await loadProcesses();
      }
      return result;
    } catch (e, stackTrace) {
      _errorMessage = '恢复进程失败';
      unawaited(_logManager.logError(
        'resumeProcess failed',
        'ProcessManagerProvider',
        stackTrace,
      ));
      notifyListeners();
      return false;
    }
  }

  // 刷新进程列表
  Future<void> refreshProcesses() async {
    await loadProcesses();
  }

  // 获取进程详情（委托 ProcessAnalyzerService）
  Future<ProcessDetail?> getProcessDetail(int pid) async {
    return _analyzer.getProcessDetail(pid);
  }

  // 分析指定进程并填充风险详情（Requirement: 进程详情与优先级、进程风险分析）
  Future<void> analyzeProcess(int pid) async {
    _isAnalyzing = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final detail = await _analyzer.getProcessDetail(pid);
      if (detail != null) {
        final risk = await _analyzer.assessProcessRisk(pid);
        final deps = await _analyzer.analyzeDependencies(pid);
        _processDetail = ProcessDetail(
          basicInfo: detail.basicInfo,
          detailedInfo: detail.detailedInfo,
          riskAssessment: risk,
          dependencies: deps,
        );
      } else {
        _processDetail = null;
      }
    } catch (e, stackTrace) {
      _errorMessage = '分析进程失败';
      // 失败时清空陈旧详情，避免界面显示上一次成功分析的残留数据
      _processDetail = null;
      unawaited(_logManager.logError(
        'analyzeProcess failed',
        'ProcessManagerProvider',
        stackTrace,
      ));
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }
}

// 注：ProcessSortType 已在 models/process_info.dart 定义，
// 此处不再重复定义以避免枚举不一致。
