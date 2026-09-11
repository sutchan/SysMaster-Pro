// 进程管理·变更操作组：结束/降优先级/挂起等变更方法。
part of 'process_manager_provider.dart';

mixin ProcessManagerMutations on ChangeNotifier {
  // 宿主类字段（part 同库私有可见；由宿主类的 final 字段实现）
  ProcessManagerPort get _service;
  ProcessAnalyzerPort get _analyzer;
  LogManager get _logManager;
  String? get _mutationError;
  set _mutationError(String? value);
  bool get _isAnalyzing;
  set _isAnalyzing(bool value);
  ProcessDetail? get _processDetail;
  set _processDetail(ProcessDetail? value);

  Future<void> loadProcesses();

  // 终止进程
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      final result = await _service.terminateProcess(pid, force);
      if (result) {
        await loadProcesses();
      }
      return result;
    } on Object catch (e, st) {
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
    } on Object catch (e, st) {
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
    } on Object catch (e, st) {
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
    } on Object catch (e, st) {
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
    } on Object catch (e, st) {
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
