import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../modules/log_manager.dart' as log;
import '../utils/system_optimizer_util.dart';
import '../modules/memory_cleaner.dart' show OperationCanceledError;

/// 优化项数据模型
class OptimizationItem {
  final String title;
  final String description;
  bool isSelected;
  final IconData icon;

  OptimizationItem({
    required this.title,
    required this.description,
    required this.isSelected,
    required this.icon,
  });

  OptimizationItem copyWith({
    String? title,
    String? description,
    bool? isSelected,
    IconData? icon,
  }) {
    return OptimizationItem(
      title: title ?? this.title,
      description: description ?? this.description,
      isSelected: isSelected ?? this.isSelected,
      icon: icon ?? this.icon,
    );
  }
}

/// 启动项数据模型
class StartupApp {
  final String name;
  final String executable;
  bool isEnabled;
  final String priority;
  final String source;

  StartupApp({
    required this.name,
    required this.executable,
    required this.isEnabled,
    required this.priority,
    required this.source,
  });

  StartupApp copyWith({
    String? name,
    String? executable,
    bool? isEnabled,
    String? priority,
    String? source,
  }) {
    return StartupApp(
      name: name ?? this.name,
      executable: executable ?? this.executable,
      isEnabled: isEnabled ?? this.isEnabled,
      priority: priority ?? this.priority,
      source: source ?? this.source,
    );
  }
}

/// 服务信息数据模型
class ServiceInfo {
  final String name;
  final String displayName;
  final String status;
  String startupType;
  bool isAutoStart;

  ServiceInfo({
    required this.name,
    required this.displayName,
    required this.status,
    required this.startupType,
    required this.isAutoStart,
  });

  ServiceInfo copyWith({
    String? name,
    String? displayName,
    String? status,
    String? startupType,
    bool? isAutoStart,
  }) {
    return ServiceInfo(
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      status: status ?? this.status,
      startupType: startupType ?? this.startupType,
      isAutoStart: isAutoStart ?? this.isAutoStart,
    );
  }
}

/// 垃圾文件信息数据模型
class JunkFileInfo {
  final String type;
  final String path;
  final int size;
  bool isSelected;

  JunkFileInfo({
    required this.type,
    required this.path,
    required this.size,
    this.isSelected = true,
  });

  JunkFileInfo copyWith({
    String? type,
    String? path,
    int? size,
    bool? isSelected,
  }) {
    return JunkFileInfo(
      type: type ?? this.type,
      path: path ?? this.path,
      size: size ?? this.size,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

/// 系统优化器状态类
class SystemOptimizerState {
  final List<OptimizationItem> optimizationItems;
  final List<JunkFileInfo> junkFiles;
  final List<StartupApp> startupApps;
  final List<ServiceInfo> services;
  final bool isLoading;
  final String? error;
  final double scanProgress;
  final double cleanProgress;

  SystemOptimizerState({
    this.optimizationItems = const [],
    this.junkFiles = const [],
    this.startupApps = const [],
    this.services = const [],
    this.isLoading = false,
    this.error,
    this.scanProgress = 0.0,
    this.cleanProgress = 0.0,
  });

  SystemOptimizerState copyWith({
    List<OptimizationItem>? optimizationItems,
    List<JunkFileInfo>? junkFiles,
    List<StartupApp>? startupApps,
    List<ServiceInfo>? services,
    bool? isLoading,
    String? error,
    double? scanProgress,
    double? cleanProgress,
  }) {
    return SystemOptimizerState(
      optimizationItems: optimizationItems ?? this.optimizationItems,
      junkFiles: junkFiles ?? this.junkFiles,
      startupApps: startupApps ?? this.startupApps,
      services: services ?? this.services,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      scanProgress: scanProgress ?? this.scanProgress,
      cleanProgress: cleanProgress ?? this.cleanProgress,
    );
  }
}

/// 系统优化器Provider类
class SystemOptimizerProvider extends ChangeNotifier {
  SystemOptimizerState _state = SystemOptimizerState();
  SystemOptimizerState get state => _state;

  /// 初始化数据
  Future<void> initialize() async {
    try {
      _updateState(isLoading: true);
      
      // 获取默认优化项
      final defaultItems = _getDefaultOptimizationItems();
      
      // 模拟获取启动项和服务数据
      final startupApps = await _fetchStartupApps();
      final services = await _fetchServices();
      
      _updateState(
        optimizationItems: defaultItems,
        startupApps: startupApps,
        services: services,
        isLoading: false,
      );
      
      log.LogManager.logInfo('系统优化器数据初始化完成', 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        error: '初始化失败: $e',
        isLoading: false,
      );
      log.LogManager.logError('初始化系统优化器数据失败: $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 获取默认优化项
  List<OptimizationItem> _getDefaultOptimizationItems() {
    return [
      OptimizationItem(
        title: '清理系统垃圾文件',
        description: '清理临时文件、缓存和日志文件',
        isSelected: true,
        icon: Icons.delete_outline,
      ),
      OptimizationItem(
        title: '优化启动项',
        description: '禁用不必要的启动程序',
        isSelected: true,
        icon: Icons.launch_outlined,
      ),
      OptimizationItem(
        title: '优化系统服务',
        description: '调整服务启动类型，提升系统性能',
        isSelected: true,
        icon: Icons.settings_suggest_outlined,
      ),
    ];
  }

  /// 切换优化项选中状态
  void toggleOptimizationItem(String title, bool isSelected) {
    final updatedItems = _state.optimizationItems.map((item) {
      if (item.title == title) {
        return item.copyWith(isSelected: isSelected);
      }
      return item;
    }).toList();

    _updateState(optimizationItems: updatedItems);
    log.LogManager.logInfo('优化项$title状态更改为$isSelected', 'SystemOptimizerProvider');
  }

  /// 扫描垃圾文件
  Future<void> scanJunkFiles({
    Function(double progress, String message)? onProgress,
  }) async {
    try {
      _updateState(isLoading: true, scanProgress: 0.0);
      onProgress?.call(0.0, '开始扫描垃圾文件...');
      
      // 模拟扫描过程
      final List<JunkFileInfo> foundFiles = [];
      
      // 模拟临时文件扫描
      await Future.delayed(const Duration(seconds: 1));
      foundFiles.addAll([
        JunkFileInfo(type: '临时文件', path: 'C:\\Windows\\Temp\\', size: 256 * 1024 * 1024),
        JunkFileInfo(type: '临时文件', path: 'C:\\Users\\AppData\\Local\\Temp\\', size: 128 * 1024 * 1024),
      ]);
      onProgress?.call(0.3, '扫描临时文件完成');
      _updateState(scanProgress: 0.3);
      
      // 模拟缓存文件扫描
      await Future.delayed(const Duration(seconds: 1));
      foundFiles.addAll([
        JunkFileInfo(type: '浏览器缓存', path: 'C:\\Users\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache\\', size: 512 * 1024 * 1024),
        JunkFileInfo(type: '系统缓存', path: 'C:\\Windows\\Prefetch\\', size: 64 * 1024 * 1024),
      ]);
      onProgress?.call(0.6, '扫描缓存文件完成');
      _updateState(scanProgress: 0.6);
      
      // 模拟日志文件扫描
      await Future.delayed(const Duration(seconds: 1));
      foundFiles.addAll([
        JunkFileInfo(type: '系统日志', path: 'C:\\Windows\\Logs\\', size: 32 * 1024 * 1024),
        JunkFileInfo(type: '应用日志', path: 'C:\\ProgramData\\', size: 16 * 1024 * 1024),
      ]);
      onProgress?.call(0.9, '扫描日志文件完成');
      _updateState(scanProgress: 0.9);
      
      // 完成扫描
      await Future.delayed(const Duration(seconds: 1));
      _updateState(
        junkFiles: foundFiles,
        isLoading: false,
        scanProgress: 1.0,
      );
      onProgress?.call(1.0, '扫描完成，找到${foundFiles.length}个垃圾文件');
      
      log.LogManager.logInfo('垃圾文件扫描完成，找到${foundFiles.length}个文件', 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        error: '扫描失败: $e',
        isLoading: false,
      );
      log.LogManager.logError('扫描垃圾文件失败: $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 清理垃圾文件
  Future<void> cleanJunkFiles({
    Function(double progress, String message)? onProgress,
  }) async {
    try {
      _updateState(isLoading: true, cleanProgress: 0.0);
      onProgress?.call(0.0, '开始清理垃圾文件...');
      
      // 筛选出选中的垃圾文件
      final selectedFiles = _state.junkFiles.where((file) => file.isSelected).toList();
      
      if (selectedFiles.isEmpty) {
        _updateState(isLoading: false);
        onProgress?.call(1.0, '没有选中的垃圾文件需要清理');
        return;
      }
      
      // 模拟清理过程
      for (int i = 0; i < selectedFiles.length; i++) {
        final file = selectedFiles[i];
        await Future.delayed(const Duration(milliseconds: 500));
        
        final progress = (i + 1) / selectedFiles.length;
        _updateState(cleanProgress: progress);
        onProgress?.call(progress, '正在清理: ${file.type} (${i+1}/${selectedFiles.length})');
      }
      
      // 更新剩余的垃圾文件列表（移除已清理的）
      final remainingFiles = _state.junkFiles.where((file) => !file.isSelected).toList();
      
      _updateState(
        junkFiles: remainingFiles,
        isLoading: false,
        cleanProgress: 1.0,
      );
      
      onProgress?.call(1.0, '清理完成，成功清理${selectedFiles.length}个文件');
      log.LogManager.logInfo('垃圾文件清理完成，清理了${selectedFiles.length}个文件', 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        error: '清理失败: $e',
        isLoading: false,
      );
      log.LogManager.logError('清理垃圾文件失败: $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 执行系统优化
  Future<void> runOptimization(
    List<OptimizationItem> selectedItems,
    {Function(double progress, String message)? onProgress,
  }) async {
    try {
      _updateState(isLoading: true);
      double overallProgress = 0.0;
      final totalSteps = selectedItems.length;
      
      for (int i = 0; i < selectedItems.length; i++) {
        // 检查是否已被取消
        _checkIfCanceled();
        
        final item = selectedItems[i];
        final stepProgress = 1.0 / totalSteps;
        
        // 根据选中的优化项执行相应操作
        if (item.title == '清理系统垃圾文件') {
          onProgress?.call(overallProgress, '正在清理系统垃圾文件...');
          await scanJunkFiles();
          if (_state.junkFiles.isNotEmpty) {
            await cleanJunkFiles();
          }
        } else if (item.title == '优化启动项') {
          onProgress?.call(overallProgress, '正在优化启动项...');
          // 模拟禁用一些启动项
          await Future.delayed(const Duration(seconds: 2));
          _checkIfCanceled(); // 添加取消检查点
          final optimizedApps = _state.startupApps.map((app) {
            if (app.name.toLowerCase().contains('updater') || 
                app.name.toLowerCase().contains('helper')) {
              return app.copyWith(isEnabled: false);
            }
            return app;
          }).toList();
          _updateState(startupApps: optimizedApps);
        } else if (item.title == '优化系统服务') {
          onProgress?.call(overallProgress, '正在优化系统服务...');
          // 模拟优化服务
          await Future.delayed(const Duration(seconds: 2));
          _checkIfCanceled(); // 添加取消检查点
          final optimizedServices = _state.services.map((service) {
            if (service.name.toLowerCase().contains('diagnostic') ||
                service.name.toLowerCase().contains('report')) {
              return service.copyWith(
                startupType: 'Manual',
                isAutoStart: false
              );
            }
            return service;
          }).toList();
          _updateState(services: optimizedServices);
        }
        
        overallProgress += stepProgress;
        onProgress?.call(overallProgress, '已完成 ${(overallProgress * 100).toInt()}%');
      }
      
      _updateState(isLoading: false);
      log.LogManager.logInfo('系统优化完成，执行了$totalSteps项优化', 'SystemOptimizerProvider');
    } catch (e) {
      if (e is OperationCanceledError) {
        _updateState(
          error: '优化已取消',
          isLoading: false,
        );
        log.LogManager.logInfo('系统优化操作已取消', 'SystemOptimizerProvider');
      } else {
        _updateState(
          error: '优化失败: $e',
          isLoading: false,
        );
        log.LogManager.logError('执行系统优化失败: $e', 'SystemOptimizerProvider');
      }
      rethrow;
    }
  }
  
  /// 取消当前正在执行的优化操作
  void cancelOptimization() {
    _isCanceled = true;
    log.LogManager.logInfo('优化操作已取消', 'SystemOptimizerProvider');
  }
  
  /// 检查是否已被取消，如果已取消则抛出异常
  void _checkIfCanceled() {
    // 检查SystemOptimizerUtil中的取消状态
    if (SystemOptimizerUtil.instance.isOperationCanceled) {
      throw OperationCanceledError('操作已被用户取消');
    }
  }

  /// 切换启动项状态
  Future<void> toggleStartupApp(String name, bool isEnabled) async {
    try {
      _updateState(isLoading: true);
      
      // 模拟切换启动项状态
      await Future.delayed(const Duration(milliseconds: 500));
      
      final updatedApps = _state.startupApps.map((app) {
        if (app.name == name) {
          return app.copyWith(isEnabled: isEnabled);
        }
        return app;
      }).toList();
      
      _updateState(
        startupApps: updatedApps,
        isLoading: false,
      );
      
      log.LogManager.logInfo('启动项$name状态更改为${isEnabled ? '启用' : '禁用'}', 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        error: '修改启动项失败: $e',
        isLoading: false,
      );
      log.LogManager.logError('切换启动项$name状态失败: $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 切换服务自动启动状态
  Future<void> toggleServiceAutoStart(String displayName, bool isAutoStart) async {
    try {
      _updateState(isLoading: true);
      
      // 模拟修改服务启动类型
      await Future.delayed(const Duration(milliseconds: 500));
      
      final updatedServices = _state.services.map((service) {
        if (service.displayName == displayName) {
          return service.copyWith(
            isAutoStart: isAutoStart,
            startupType: isAutoStart ? 'Automatic' : 'Manual',
          );
        }
        return service;
      }).toList();
      
      _updateState(
        services: updatedServices,
        isLoading: false,
      );
      
      log.LogManager.logInfo('服务$displayName自动启动状态更改为$isAutoStart', 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        error: '修改服务失败: $e',
        isLoading: false,
      );
      log.LogManager.logError('切换服务$displayName启动类型失败: $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 切换垃圾文件选中状态
  void toggleJunkFileSelection(String path, bool isSelected) {
    final updatedFiles = _state.junkFiles.map((file) {
      if (file.path == path) {
        return file.copyWith(isSelected: isSelected);
      }
      return file;
    }).toList();

    _updateState(junkFiles: updatedFiles);
  }

  /// 清除错误信息
  void clearError() {
    _updateState(error: null);
  }

  /// 取消当前正在执行的优化操作
  void cancelOptimization() {
    try {
      SystemOptimizerUtil.instance.cancelOperation();
      log.LogManager.logInfo('取消系统优化操作', 'SystemOptimizerProvider');
    } catch (e) {
      log.LogManager.logError('取消优化操作失败: $e', 'SystemOptimizerProvider');
    }
  }

  /// 获取模拟启动项列表
  Future<List<StartupApp>> _fetchStartupApps() async {
    // 模拟从系统获取启动项
    await Future.delayed(const Duration(seconds: 1));
    return [
      StartupApp(
        name: 'Chrome',
        executable: 'C:\\Program Files\\Google\\Chrome\\chrome.exe',
        isEnabled: true,
        priority: 'Medium',
        source: 'Registry',
      ),
      StartupApp(
        name: 'Spotify',
        executable: 'C:\\Users\\AppData\\Roaming\\Spotify\\Spotify.exe',
        isEnabled: true,
        priority: 'Medium',
        source: 'Registry',
      ),
      StartupApp(
        name: 'Discord',
        executable: 'C:\\Users\\AppData\\Local\\Discord\\Update.exe',
        isEnabled: true,
        priority: 'Medium',
        source: 'Registry',
      ),
      StartupApp(
        name: 'OneDrive',
        executable: 'C:\\Users\\AppData\\Local\\Microsoft\\OneDrive\\OneDrive.exe',
        isEnabled: true,
        priority: 'High',
        source: 'Registry',
      ),
    ];
  }

  /// 获取模拟服务列表
  Future<List<ServiceInfo>> _fetchServices() async {
    // 模拟从系统获取服务
    await Future.delayed(const Duration(seconds: 1));
    return [
      ServiceInfo(
        name: 'wuauserv',
        displayName: 'Windows Update',
        status: 'Running',
        startupType: 'Automatic',
        isAutoStart: true,
      ),
      ServiceInfo(
        name: 'bits',
        displayName: 'Background Intelligent Transfer Service',
        status: 'Running',
        startupType: 'Manual',
        isAutoStart: false,
      ),
      ServiceInfo(
        name: 'wudfsvc',
        displayName: 'Windows Driver Foundation - User-mode Driver Framework',
        status: 'Running',
        startupType: 'Automatic',
        isAutoStart: true,
      ),
      ServiceInfo(
        name: 'DiagnosticPolicyService',
        displayName: 'Diagnostic Policy Service',
        status: 'Running',
        startupType: 'Automatic',
        isAutoStart: true,
      ),
    ];
  }

  /// 更新状态并通知监听器
  void _updateState({
    List<OptimizationItem>? optimizationItems,
    List<JunkFileInfo>? junkFiles,
    List<StartupApp>? startupApps,
    List<ServiceInfo>? services,
    bool? isLoading,
    String? error,
    double? scanProgress,
    double? cleanProgress,
  }) {
    _state = _state.copyWith(
      optimizationItems: optimizationItems,
      junkFiles: junkFiles,
      startupApps: startupApps,
      services: services,
      isLoading: isLoading,
      error: error,
      scanProgress: scanProgress,
      cleanProgress: cleanProgress,
    );
    notifyListeners();
  }
}

/// 全局Provider实例
final systemOptimizerProvider = ChangeNotifierProvider<SystemOptimizerProvider>(
  create: (ref) => SystemOptimizerProvider(),
);
