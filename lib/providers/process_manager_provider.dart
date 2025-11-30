// 文件名: process_manager_provider.dart
// 版本号: 1.0.6
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 进程管理状态管理，使用Provider管理进程数据

import 'package:flutter/material.dart';
import '../models/process_info.dart';
import '../services/process_manager_service.dart';
import '../services/process_analyzer_service.dart';

/// 进程管理状态管理
class ProcessManagerProvider extends ChangeNotifier {
  /// 进程管理服务
  final ProcessManagerService _processService = ProcessManagerService();
  
  /// 进程分析服务
  final ProcessAnalyzerService _analyzerService = ProcessAnalyzerService();
  
  /// 进程列表
  List<ProcessInfo> _processList = [];
  
  /// 进程树
  List<ProcessTreeItem> _processTree = [];
  
  /// 选中的进程
  ProcessInfo? _selectedProcess;
  
  /// 进程详细信息
  ProcessDetail? _processDetail;
  
  /// 进程风险评估
  ProcessRiskAssessment? _riskAssessment;
  
  /// 资源使用分析
  ResourceUsageAnalysis? _resourceUsageAnalysis;
  
  /// 依赖分析
  DependencyAnalysis? _dependencyAnalysis;
  
  /// 是否正在加载进程列表
  bool _isLoading = false;
  
  /// 是否正在执行进程操作
  bool _isOperating = false;
  
  /// 搜索关键词
  String _searchKeyword = '';
  
  /// 排序方式
  String _sortBy = 'name';
  
  /// 是否升序排序
  bool _isAscending = true;
  
  /// 获取进程列表
  List<ProcessInfo> get processList => _processList;
  
  /// 获取进程树
  List<ProcessTreeItem> get processTree => _processTree;
  
  /// 获取选中的进程
  ProcessInfo? get selectedProcess => _selectedProcess;
  
  /// 获取进程详细信息
  ProcessDetail? get processDetail => _processDetail;
  
  /// 获取进程风险评估
  ProcessRiskAssessment? get riskAssessment => _riskAssessment;
  
  /// 获取资源使用分析
  ResourceUsageAnalysis? get resourceUsageAnalysis => _resourceUsageAnalysis;
  
  /// 获取依赖分析
  DependencyAnalysis? get dependencyAnalysis => _dependencyAnalysis;
  
  /// 获取加载状态
  bool get isLoading => _isLoading;
  
  /// 获取操作状态
  bool get isOperating => _isOperating;
  
  /// 获取搜索关键词
  String get searchKeyword => _searchKeyword;
  
  /// 获取排序方式
  String get sortBy => _sortBy;
  
  /// 获取排序方向
  bool get isAscending => _isAscending;
  
  /// 刷新进程列表
  Future<void> refreshProcessList() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _processList = await _processService.getProcessList();
      _processTree = await _processService.getProcessTree();
      
      // 如果有选中的进程，更新其信息
      if (_selectedProcess != null) {
        _selectedProcess = _processList.firstWhere(
          (process) => process.pid == _selectedProcess!.pid,
          orElse: () => _selectedProcess!,
        );
      }
    } catch (e) {
      print('刷新进程列表失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// 选择进程
  Future<void> selectProcess(ProcessInfo process) async {
    _selectedProcess = process;
    _processDetail = null;
    _riskAssessment = null;
    _resourceUsageAnalysis = null;
    _dependencyAnalysis = null;
    notifyListeners();
    
    // 加载进程详细信息
    await loadProcessDetail(process.pid);
  }
  
  /// 加载进程详细信息
  Future<void> loadProcessDetail(int pid) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _processDetail = await _processService.getProcessDetail(pid);
      _riskAssessment = await _analyzerService.assessProcessRisk(pid);
      _resourceUsageAnalysis = await _analyzerService.analyzeResourceUsage(pid);
      _dependencyAnalysis = await _analyzerService.analyzeDependencies(pid);
    } catch (e) {
      print('加载进程详细信息失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// 结束进程
  Future<bool> terminateProcess(int pid, bool force) async {
    _isOperating = true;
    notifyListeners();
    
    try {
      final result = await _processService.terminateProcess(pid, force);
      if (result) {
        // 刷新进程列表
        await refreshProcessList();
      }
      return result;
    } catch (e) {
      print('结束进程失败: $e');
      return false;
    } finally {
      _isOperating = false;
      notifyListeners();
    }
  }
  
  /// 暂停进程
  Future<bool> suspendProcess(int pid) async {
    _isOperating = true;
    notifyListeners();
    
    try {
      final result = await _processService.suspendProcess(pid);
      if (result) {
        // 刷新进程列表
        await refreshProcessList();
      }
      return result;
    } catch (e) {
      print('暂停进程失败: $e');
      return false;
    } finally {
      _isOperating = false;
      notifyListeners();
    }
  }
  
  /// 恢复进程
  Future<bool> resumeProcess(int pid) async {
    _isOperating = true;
    notifyListeners();
    
    try {
      final result = await _processService.resumeProcess(pid);
      if (result) {
        // 刷新进程列表
        await refreshProcessList();
      }
      return result;
    } catch (e) {
      print('恢复进程失败: $e');
      return false;
    } finally {
      _isOperating = false;
      notifyListeners();
    }
  }
  
  /// 调整进程优先级
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    _isOperating = true;
    notifyListeners();
    
    try {
      final result = await _processService.setProcessPriority(pid, priority);
      if (result) {
        // 刷新进程列表
        await refreshProcessList();
      }
      return result;
    } catch (e) {
      print('调整进程优先级失败: $e');
      return false;
    } finally {
      _isOperating = false;
      notifyListeners();
    }
  }
  
  /// 设置搜索关键词
  void setSearchKeyword(String keyword) {
    _searchKeyword = keyword;
    notifyListeners();
  }
  
  /// 设置排序方式
  void setSortBy(String sortBy) {
    if (_sortBy == sortBy) {
      // 如果点击的是当前排序字段，切换排序方向
      _isAscending = !_isAscending;
    } else {
      _sortBy = sortBy;
      _isAscending = true;
    }
    // 排序进程列表
    _sortProcessList();
    notifyListeners();
  }
  
  /// 排序进程列表
  void _sortProcessList() {
    _processList.sort((a, b) {
      int result = 0;
      
      switch (_sortBy) {
        case 'name':
          result = a.name.compareTo(b.name);
          break;
        case 'pid':
          result = a.pid.compareTo(b.pid);
          break;
        case 'cpuUsage':
          result = a.cpuUsage.compareTo(b.cpuUsage);
          break;
        case 'memoryUsage':
          result = a.memoryUsage.compareTo(b.memoryUsage);
          break;
        case 'priority':
          result = a.priority.index.compareTo(b.priority.index);
          break;
        case 'startTime':
          result = a.startTime.compareTo(b.startTime);
          break;
        default:
          result = a.name.compareTo(b.name);
      }
      
      return _isAscending ? result : -result;
    });
  }
  
  /// 生成进程报告
  Future<ProcessReport> generateProcessReport(int pid) async {
    return await _analyzerService.generateProcessReport(pid);
  }
  
  /// 清空选中的进程
  void clearSelectedProcess() {
    _selectedProcess = null;
    _processDetail = null;
    _riskAssessment = null;
    _resourceUsageAnalysis = null;
    _dependencyAnalysis = null;
    notifyListeners();
  }
}
