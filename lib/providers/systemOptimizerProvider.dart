/// 文件名: systemOptimizerProvider.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/systemOptimizer.dart';
import '../modules/logManager.dart' as log;

/// 系统优化提供者类
class SystemOptimizerProvider extends ChangeNotifier {
  SystemOptimizerState _state = SystemOptimizerState();
  SystemOptimizerState get state => _state;

  /// 初始化系统优化提供者
  Future<void> initialize() async {
    try {
      _updateState(isLoading: true);

      // 获取默认优化项
      final defaultItems = _getDefaultOptimizationItems();

      // 获取启动项和服务数据
      final startupApps = await _fetchStartupApps();
      final services = await _fetchServices();
      final junkFiles = await _fetchJunkFiles();

      _updateState(
        optimizationItems: defaultItems,
        startupApps: startupApps,
        services: services,
        junkFiles: junkFiles,
        isLoading: false,
      );

      log.LogManager.logInfo('系统优化提供者初始化完成', 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        error: '初始化失败: $e',
        isLoading: false,
      );
      log.LogManager.logError('初始化系统优化提供者失败: $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 获取默认优化项
  List<OptimizationItem> _getDefaultOptimizationItems() {
    return [
      OptimizationItem(
        title: '清理系统临时文件',
        description: '清理系统临时文件夹中的无用文件',
        isSelected: true,
        icon: Icons.delete_outline,
        severity: OptimizationSeverity.high,
      ),
      OptimizationItem(
        title: '优化启动项',
        description: '禁用不必要的启动程序',
        isSelected: true,
        icon: Icons.launch_outlined,
        severity: OptimizationSeverity.medium,
      ),
      OptimizationItem(
        title: '优化服务',
        description: '调整系统服务的启动类型',
        isSelected: false,
        icon: Icons.settings_system_daydream,
        severity: OptimizationSeverity.medium,
      ),
      OptimizationItem(
        title: '内存优化',
        description: '清理系统内存',
        isSelected: true,
        icon: Icons.memory,
        severity: OptimizationSeverity.high,
      ),
      OptimizationItem(
        title: '网络设置优化',
        description: '优化TCP/IP设置和DNS配置',
        isSelected: false,
        icon: Icons.wifi,
        severity: OptimizationSeverity.low,
      ),
    ];
  }

  /// 获取启动项数据
  Future<List<StartupApp>> _fetchStartupApps() async {
    // 模拟获取数据
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      StartupApp(
        id: '1',
        name: 'SysMaster-Pro',
        path: 'C:\\Program Files\\SysMaster\\SysMaster-Pro.exe',
        isEnabled: true,
        impactScore: 3,
      ),
      StartupApp(
        id: '2',
        name: 'Chrome',
        path: 'C:\\Program Files\\Google\\Chrome\\chrome.exe',
        isEnabled: true,
        impactScore: 5,
      ),
      StartupApp(
        id: '3',
        name: 'Discord',
        path: 'C:\\Program Files\\Discord\\Discord.exe',
        isEnabled: true,
        impactScore: 4,
      ),
      StartupApp(
        id: '4',
        name: 'Steam',
        path: 'C:\\Program Files\\Steam\\Steam.exe',
        isEnabled: false,
        impactScore: 6,
      ),
      StartupApp(
        id: '5',
        name: 'Microsoft Office',
        path: 'C:\\Program Files\\Microsoft Office\\Office16\\OUTLOOK.EXE',
        isEnabled: true,
        impactScore: 4,
      ),
    ];
  }

  /// 获取系统服务数据
  Future<List<SystemService>> _fetchServices() async {
    // 模拟获取数据
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      SystemService(
        id: '1',
        name: 'Windows Update',
        description: 'Windows更新服务',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        isOptimized: false,
        canBeDisabled: true,
      ),
      SystemService(
        id: '2',
        name: 'Print Spooler',
        description: '打印后台处理服务',
        status: ServiceStatus.stopped,
        startupType: ServiceStartupType.automatic,
        isOptimized: true,
        canBeDisabled: true,
      ),
      SystemService(
        id: '3',
        name: 'Windows Search',
        description: 'Windows搜索服务',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        isOptimized: false,
        canBeDisabled: true,
      ),
      SystemService(
        id: '4',
        name: 'Firewall',
        description: 'Windows防火墙服务',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        isOptimized: false,
        canBeDisabled: false,
      ),
      SystemService(
        id: '5',
        name: 'Background Intelligent Transfer Service',
        description: '后台智能传输服务',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        isOptimized: true,
        canBeDisabled: true,
      ),
    ];
  }

  /// 更新优化项选择状态
  void updateOptimizationItemSelection(String title, bool isSelected) {
    final updatedItems = _state.optimizationItems.map((item) {
      if (item.title == title) {
        return item.copyWith(isSelected: isSelected);
      }
      return item;
    }).toList();

    _updateState(optimizationItems: updatedItems);
  }

  /// 更新启动项状态
  void updateStartupAppStatus(String id, bool isEnabled) {
    final updatedApps = _state.startupApps.map((app) {
      if (app.id == id) {
        return app.copyWith(isEnabled: isEnabled);
      }
      return app;
    }).toList();

    _updateState(startupApps: updatedApps);
  }

  /// 获取垃圾文件数据
  Future<List<JunkFile>> _fetchJunkFiles() async {
    // 模拟获取数据
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      JunkFile(
        id: '1',
        name: 'temp_20231021_001.tmp',
        path: 'C:\\Windows\\Temp\\temp_20231021_001.tmp',
        sizeBytes: 1024 * 1024 * 5, // 5MB
        category: '系统临时文件',
        lastAccessed: DateTime.now().subtract(const Duration(days: 7)),
      ),
      JunkFile(
        id: '2',
        name: 'chrome_cache_001',
        path: 'C:\\Users\\User\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache\\chrome_cache_001',
        sizeBytes: 1024 * 1024 * 15, // 15MB
        category: '浏览器缓存',
        lastAccessed: DateTime.now().subtract(const Duration(days: 3)),
      ),
      JunkFile(
        id: '3',
        name: 'log_20231021.txt',
        path: 'C:\\ProgramData\\SysMaster-Pro\\logs\\log_20231021.txt',
        sizeBytes: 1024 * 512, // 512KB
        category: '应用程序日志',
        lastAccessed: DateTime.now().subtract(const Duration(days: 10)),
      ),
      JunkFile(
        id: '4',
        name: 'installer_cache_001.msi',
        path: 'C:\\Windows\\Installer\\installer_cache_001.msi',
        sizeBytes: 1024 * 1024 * 25, // 25MB
        category: '安装程序缓存',
        lastAccessed: DateTime.now().subtract(const Duration(days: 30)),
      ),
      JunkFile(
        id: '5',
        name: 'recycle_bin_file_001',
        path: 'C:\\$Recycle.Bin\\S-1-5-21-1234567890-1234567890-1234567890-1000\\recycle_bin_file_001',
        sizeBytes: 1024 * 1024 * 8, // 8MB
        category: '回收站文件',
        lastAccessed: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }

  /// 更新服务启动类型
  void updateServiceStartupType(String id, ServiceStartupType startupType) {
    final updatedServices = _state.services.map((service) {
      if (service.id == id) {
        return service.copyWith(
          startupType: startupType,
          isOptimized: true,
        );
      }
      return service;
    }).toList();

    _updateState(services: updatedServices);
  }

  /// 应用优化
  Future<void> applyOptimizations() async {
    try {
      _updateState(isApplying: true, cleanProgress: 0);

      // 获取选中的优化项
      final selectedItems = _state.optimizationItems.where((item) => item.isSelected).toList();

      // 模拟应用优化过程
      for (int i = 0; i < selectedItems.length; i++) {
        final item = selectedItems[i];
        _updateState(currentOptimizationStep: item.title);

        // 更新进度
        for (int progress = 0; progress <= 100; progress += 20) {
          final overallProgress = ((i * 100 + progress) / selectedItems.length).round();
          _updateState(cleanProgress: overallProgress);
          await Future.delayed(const Duration(milliseconds: 200));
        }

        log.LogManager.logInfo('完成优化项: ${item.title}', 'SystemOptimizerProvider');
      }

      // 保存优化设置
      await _saveOptimizationSettings();

      _updateState(
        isApplying: false,
        cleanProgress: 100,
        lastOptimizationTime: DateTime.now(),
      );

      log.LogManager.logInfo('优化应用完成', 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        isApplying: false,
        error: '应用优化失败: $e',
      );
      log.LogManager.logError('应用系统优化失败: $e', 'SystemOptimizerProvider');
    }
  }

  /// 保存优化设置
  Future<void> _saveOptimizationSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 保存优化项选择状态
      final selectedItemsJson = _state.optimizationItems
          .map((item) => {'title': item.title, 'isSelected': item.isSelected})
          .toList();
      await prefs.setString(
          'optimization_items',
          // 注意：这里应该使用jsonEncode，而不是toString()
          selectedItemsJson.toString());

      // 保存启动项状态
      final startupAppsJson = _state.startupApps
          .map((app) => {'id': app.id, 'isEnabled': app.isEnabled})
          .toList();
      await prefs.setString('startup_apps', startupAppsJson.toString());

      // 保存服务设置
      final servicesJson = _state.services
          .where((service) => service.isOptimized)
          .map((service) => {
                'id': service.id,
                'startupType': service.startupType.index,
              })
          .toList();
      await prefs.setString('optimized_services', servicesJson.toString());

      // 保存最后优化时间
      await prefs.setInt('last_optimization_time', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      log.LogManager.logError('保存优化设置失败: $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 加载优化设置
  Future<void> loadOptimizationSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 加载最后优化时间
      final lastOptimizationTimeMillis = prefs.getInt('last_optimization_time');
      if (lastOptimizationTimeMillis != null) {
        _updateState(
            lastOptimizationTime: DateTime.fromMillisecondsSinceEpoch(lastOptimizationTimeMillis));
      }

      // 注意：这里需要实现完整的加载逻辑
    } catch (e) {
      log.LogManager.logError('加载优化设置失败: $e', 'SystemOptimizerProvider');
    }
  }

  /// 重置优化项
  void resetOptimizationItems() {
    final defaultItems = _getDefaultOptimizationItems();
    _updateState(optimizationItems: defaultItems);
  }

  /// 撤销服务优化
  void undoServiceOptimizations() {
    final updatedServices = _state.services.map((service) {
      if (service.isOptimized && service.canBeDisabled) {
        return service.copyWith(
          startupType: ServiceStartupType.automatic,
          isOptimized: false,
        );
      }
      return service;
    }).toList();

    _updateState(services: updatedServices);
  }

  /// 撤销启动项优化
  void undoStartupOptimizations() {
    final updatedApps = _state.startupApps.map((app) {
      if (!app.isEnabled) {
        return app.copyWith(isEnabled: true);
      }
      return app;
    }).toList();

    _updateState(startupApps: updatedApps);
  }

  /// 获取启动项优化建议
  List<OptimizationSuggestion> getStartupOptimizationSuggestions() {
    final suggestions = <OptimizationSuggestion>[];

    // 查找高影响的启用启动项
    final highImpactApps = _state.startupApps
        .where((app) => app.isEnabled && app.impactScore >= 4)
        .toList();

    if (highImpactApps.isNotEmpty) {
      suggestions.add(OptimizationSuggestion(
        title: '禁用高影响启动项',
        description: '禁用${highImpactApps.length}个高影响启动项可以显著提高系统启动速度',
        severity: OptimizationSeverity.high,
        affectedItems: highImpactApps.map((app) => app.name).toList(),
      ));
    }

    return suggestions;
  }

  /// 获取服务优化建议
  List<OptimizationSuggestion> getServiceOptimizationSuggestions() {
    final suggestions = <OptimizationSuggestion>[];

    // 查找可优化的服务
    final optimizableServices = _state.services
        .where((service) =>
            service.canBeDisabled &&
            service.startupType == ServiceStartupType.automatic &&
            !service.isOptimized)
        .toList();

    if (optimizableServices.isNotEmpty) {
      suggestions.add(OptimizationSuggestion(
        title: '优化系统服务',
        description: '调整${optimizableServices.length}个系统服务的启动类型可以提高系统性能',
        severity: OptimizationSeverity.medium,
        affectedItems: optimizableServices.map((service) => service.name).toList(),
      ));
    }

    return suggestions;
  }

  /// 计算优化评分
  int calculateOptimizationScore() {
    // 基础评分
    int score = 100;

    // 每个高影响启用的启动项减10分
    final highImpactEnabledApps = _state.startupApps
        .where((app) => app.isEnabled && app.impactScore >= 4)
        .length;
    score -= highImpactEnabledApps * 10;

    // 每个未优化的可优化服务减5分
    final unoptimizedServices = _state.services
        .where((service) =>
            service.canBeDisabled &&
            service.startupType == ServiceStartupType.automatic &&
            !service.isOptimized)
        .length;
    score -= unoptimizedServices * 5;

    // 确保评分在0-100之间
    return score.clamp(0, 100);
  }

  /// 执行全面优化
  Future<void> performFullOptimization(Function(double, String) progressCallback) async {
    try {
      _updateState(isApplying: true, currentOptimizationStep: '准备优化...');

      final items = _state.optimizationItems.where((item) => item.isSelected).toList();
      
      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        final progress = (i + 1) / items.length;
        
        _updateState(
          currentOptimizationStep: '正在执行: ${item.title}',
          cleanProgress: (progress * 100).round(),
        );
        
        progressCallback(progress, '正在执行: ${item.title}');
        
        // 模拟优化过程
        await Future.delayed(const Duration(seconds: 1));
        
        log.LogManager.logInfo('执行优化项: ${item.title}', 'SystemOptimizerProvider');
      }

      // 更新最后优化时间
      _updateState(
        lastOptimizationTime: DateTime.now(),
        isApplying: false,
        currentOptimizationStep: '优化完成',
      );

      log.LogManager.logInfo('全面优化完成', 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        error: '优化失败: $e',
        isApplying: false,
      );
      log.LogManager.logError('全面优化失败: $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 清除错误信息
  void clearError() {
    _updateState(error: null);
  }

  /// 更新状态
  void _updateState({
    List<OptimizationItem>? optimizationItems,
    List<StartupApp>? startupApps,
    List<SystemService>? services,
    bool? isLoading,
    bool? isApplying,
    String? currentOptimizationStep,
    int? cleanProgress,
    String? error,
    DateTime? lastOptimizationTime,
  }) {
    _state = _state.copyWith(
      optimizationItems: optimizationItems,
      startupApps: startupApps,
      services: services,
      isLoading: isLoading,
      isApplying: isApplying,
      currentOptimizationStep: currentOptimizationStep,
      cleanProgress: cleanProgress,
      error: error,
      lastOptimizationTime: lastOptimizationTime,
    );
    notifyListeners();
  }
}