// lib/providers/process_manager_provider.dart v1.8.50
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/services/system/process_manager_service.dart';
import 'package:sysmaster_pro/services/system/process_analyzer_service.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/utils/async_state.dart';
import 'package:sysmaster_pro/utils/process_messages.dart';

// 进程管理器状态管理
//
// 代码审查改进（对照 docs/code_review/standard.md）：
// - §1 依赖注入：服务通过构造函数注入（默认取既有单例），移除类内硬编码依赖，便于测试。
// - §5 状态形状：用 AsyncState 密封类统一管理加载/数据/错误，替代散落的 _isLoading/_errorMessage 布尔标志。
// - §11 文案集中：错误提示统一引用 ProcessMessages，消除硬编码中文串。
// UI（process_manager_screen.dart）仅消费 isLoading / errorMessage / isAnalyzing 等 getter，保持兼容。
class ProcessManagerProvider extends ChangeNotifier {
  ProcessManagerProvider({
    ProcessManagerPort? service,
    ProcessAnalyzerPort? analyzer,
    LogManager? logManager,
  }) : _service = service ?? ProcessManagerService(),
       _analyzer = analyzer ?? ProcessAnalyzerService.instance,
       _logManager = logManager ?? LogManager();

  final ProcessManagerPort _service;
  final ProcessAnalyzerPort _analyzer;
  final LogManager _logManager;

  // 进程列表
  List<ProcessInfo> _processes = [];
  // 过滤后的进程列表
  List<ProcessInfo> _filteredProcesses = [];

  // §5 用密封状态类统一管理加载/数据/错误，替代原 _isLoading + _errorMessage 散落标志
  AsyncState<List<ProcessInfo>> _loadState =
      const AsyncState<List<ProcessInfo>>.initial();
  // 变更类操作（终止/暂停/恢复/优先级）的错误文案，与加载态错误合并后对外暴露
  String? _mutationError;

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

  // §5 加载态派生自 AsyncState，UI 无需改动
  bool get isLoading => _loadState.isLoading;

  // 获取错误信息（合并加载态与变更操作错误，保持原「最后错误」语义）
  String get errorMessage => _loadState.errorMessage ?? _mutationError ?? '';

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
    _loadState = const AsyncState.loading();
    _mutationError = null;
    notifyListeners();
    try {
      _processes = await _service.getProcesses();
      _updateFilteredProcesses();
      _calculateResourceStats();
      _loadState = AsyncState.data(_processes);
    } on Exception catch (e, st) {
      _loadState = const AsyncState.error(ProcessMessages.loadProcessFailed);
      _processes = [];
      _filteredProcesses = [];
      _logOpError('loadProcesses failed', st);
    } finally {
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
      final matchesSearch =
          _searchKeyword.isEmpty ||
          process.name.toLowerCase().contains(_searchKeyword.toLowerCase()) ||
          process.username.toLowerCase().contains(
            _searchKeyword.toLowerCase(),
          ) ||
          process.description.toLowerCase().contains(
            _searchKeyword.toLowerCase(),
          );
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
    final runningProcesses = _processes
        .where((p) => p.status == ProcessStatus.running)
        .length;
    final totalCpuUsage = _processes.fold(0.0, (sum, p) => sum + p.cpuUsage);
    final totalMemoryUsage = _processes.fold(
      0,
      (sum, p) => sum + p.memoryUsage,
    );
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
    } on Exception catch (e, st) {
      _mutationError = ProcessMessages.terminateProcessFailed;
      _logOpError('terminateProcess failed', st);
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
    } on Exception catch (e, st) {
      _mutationError = ProcessMessages.setPriorityFailed;
      _logOpError('setProcessPriority failed', st);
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
    } on Exception catch (e, st) {
      _mutationError = ProcessMessages.suspendFailed;
      _logOpError('suspendProcess failed', st);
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
    } on Exception catch (e, st) {
      _mutationError = ProcessMessages.resumeFailed;
      _logOpError('resumeProcess failed', st);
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
    _mutationError = null;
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
    } on Exception catch (e, st) {
      _mutationError = ProcessMessages.analyzeFailed;
      // 失败时清空陈旧详情，避免界面显示上一次成功分析的残留数据
      _processDetail = null;
      _logOpError('analyzeProcess failed', st);
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  // §9 错误日志集中：统一记录操作失败日志（SEC-009 由 LogManager 内部脱敏）
  void _logOpError(String label, StackTrace st) {
    unawaited(_logManager.logError(label, 'ProcessManagerProvider', st));
  }
}

// 注：ProcessSortType 已在 models/process_info.dart 定义，
// 此处不再重复定义以避免枚举不一致。
