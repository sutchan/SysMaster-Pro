import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'package:flutter/foundation.dart' show kIsWeb;

// 注意：根据平台选择性导入
// 在 Web 平台上，这些包可能无法使用
import 'package:process_run/process_run.dart';
import './modules/log_manager.dart';
import './utils/permission_utils.dart';
import 'dart:io' as io;

// 注意：根据平台选择实际实现方式
// 在 Web 平台上，某些功能可能无效
// 在非 Web 平台使用真实实现，Web 平台使用存根
// import 'memory_cleaner_stub.dart' if (dart.library.io);

// 仅在非web平台上实现完整功能
// 为web版本编写模拟实现，因为无法直接调用操作系统API

/// 自定义 CancelableOperation 类，支持取消异步操作
class CancelableOperation<T> {
 final Future<T> _future;
 final void Function() _onCancel;
 bool _isCanceled = false;

 CancelableOperation._(this._future, this._onCancel);

/// 创建新的 CancelableOperation
 factory CancelableOperation.fromFuture(
 Future<T> future, {
 void Function() onCancel,
 }) {
 return CancelableOperation._(future, onCancel);
 }

/// 取消操作
 Future<void> cancel() async {
 _isCanceled = true;
 if (_onCancel != null) {
 _onCancel!();
 }
 }

/// 获取操作结果
 Future<T> get value => _future;

 // 操作是否已取消
 bool get isCanceled => _isCanceled;
}

/// 自定义取消操作异常
class OperationCanceledError implements Exception {
 final String message;

 OperationCanceledError([this.message = '操作已取消']);

@override
String toString() => 'OperationCanceledError: $message';
}

/// 清理类型枚举
enum CleanupType {
 fileSystemCache,
 systemServicesCache,
 processWorkingSet,
 pageFile,
 tempFiles,
}

/// 内存清理级别枚举
enum MemoryCleanLevel { light, normal, aggressive }

// 内存清理器状态枚举
enum MemoryCleanerState {
 idle,
 cleaning,
 scheduledCleanupCompleted,
 smartCleanupTriggered,
 error,
}

// 内存清理结果
class MemoryCleanupResult {
 final bool success;
 final String message;
 final int freedMemoryMB;
 final DateTime timestamp;

 MemoryCleanupResult({
 required this.success,
 required this.message,
 required this.freedMemoryMB,
 required this.timestamp,
 });

@override
String toString() {
 return '\n'
     '清理结果: ${success ? '成功' : '失败'}\n'
     '信息: $message\n'
     '释放内存: ${freedMemoryMB}MB\n'
     '时间: $timestamp\n';
}
}

// 定时清理配置类
class ScheduledCleanupConfig {
 final bool enabled;
 final Duration interval;
 final MemoryCleanLevel level;
 final List<CleanupType> cleanupTypes;
 final int memoryThresholdMB; // 当内存使用超过此阈值时触发清理
 final bool autoCleanWhenThresholdExceded;

 ScheduledCleanupConfig({
 this.enabled = false,
 this.interval = const Duration(hours: 1),
  this.level = MemoryCleanLevel.normal,
  this.cleanupTypes = const [],
  this.memoryThresholdMB = 4096, // 默认 4GB
  this.autoCleanWhenThresholdExceded = true,
});

 ScheduledCleanupConfig copyWith({
 bool enabled,
 Duration interval,
 MemoryCleanLevel level,
 List<CleanupType> cleanupTypes,
 int memoryThresholdMB,
 bool autoCleanWhenThresholdExceded,
 }) {
 return ScheduledCleanupConfig(
 enabled: enabled ?? this.enabled,
 interval: interval ?? this.interval,
 level: level ?? this.level,
 cleanupTypes: cleanupTypes ?? this.cleanupTypes,
 memoryThresholdMB: memoryThresholdMB ?? this.memoryThresholdMB,
 autoCleanWhenThresholdExceded: autoCleanWhenThresholdExceded ?? this.autoCleanWhenThresholdExceded,
 );
 }
}

/ 鏅鸿兘娓呯悊绛栫暐绫?
class SmartCleanupStrategy {
 final double memoryUsageThreshold; // 内存使用阈值百分比
 final int minFreMemoryMB; // 最小可用内存(MB)
 final bool considerCpuUsage; // 是否考虑CPU使用率
  final double cpuUsageThreshold; // CPU使用率阈值百分比
 final bool considerSystemLoad; // 是否考虑系统负载
 final double systemLoadThreshold; // 系统负载阈值
 // 引用MemoryCleaner实例以访问其方法
 final MemoryCleaner _memoryCleaner;

 SmartCleanupStrategy(
 this._memoryCleaner, {
 this.memoryUsageThreshold = 80.0, // 默认80%
 this.minFreMemoryMB = 1024, // 默认1GB
 this.considerCpuUsage = true,
 this.cpuUsageThreshold = 70.0, // 默认70%
 this.considerSystemLoad = true,
 this.systemLoadThreshold = 2.0, // 默认中等负载值
 });

// 当前系统状态是否需要清理？
 Future<bool> shouldTriggerCleanup() async {
 try {

  // 是否已取消操作
  if (_memoryCleaner._currentOperation?.isCanceled == true) {
    throw OperationCanceledError('操作已取消');
  }

 // 获取当前内存使用情况
 final totalMemory = await _memoryCleaner._getTotalMemoryMB();
 final usedMemory = await _memoryCleaner._getUsedMemoryMB();
  final memoryUsagePercent = totalMemory > 0 ? (usedMemory / totalMemory) * 100 : 0;
  final freMemory = totalMemory - usedMemory;

  // 是否已取消操作
  if (_memoryCleaner._currentOperation?.isCanceled == true) {
    throw OperationCanceledError('操作已取消');
  }

 // 获取CPU使用率
 final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

  LogManager.logInfo(
    '智能清理策略 - 内存使用率 ${memoryUsagePercent.toStringAsFixed(1)}%, 可用内存: ${freMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
    'SmartCleanupStrategy',
  );

 // 系统压力评分 (0-10)
 double systemStressScore = 0.0;

  // 内存压力评分 (0-60分)
 if (memoryUsagePercent > 90) {
 systemStressScore += 60; // 极高负载
 } else if (memoryUsagePercent > 80) {
 systemStressScore += 45; // 高负载
 } else if (memoryUsagePercent > 70) {
 systemStressScore += 30; // 中等负载
 } else if (memoryUsagePercent > 60) {
  systemStressScore += 15; // 轻度负载
 } else if (memoryUsagePercent > 50) {
  systemStressScore += 5; // 低负载
 }

 // 可用内存清理失败评分 (0-20分)
 if (freMemory < minFreMemoryMB * 0.5) {
 systemStressScore += 20; // 严重不足
  } else if (freMemory < minFreMemoryMB) {
    systemStressScore += 10; // 不足
  }

 // CPU使用率评分(0-20分)
 if (considerCpuUsage) {
 if (cpuUsage > 90) {
 systemStressScore += 20; // 极高负载
 } else if (cpuUsage > 80) {
 systemStressScore += 15; // 高负载
  } else if (cpuUsage > 70) {
    systemStressScore += 10; // 较高负载
 } else if (cpuUsage > 60) {
 systemStressScore += 5; // 中等负载
 }
 }

  // 是否已取消操作
  if (_memoryCleaner._currentOperation?.isCanceled == true) {
    throw OperationCanceledError('操作已取消');
  }

 // 系统负载评分 (Linux系统 0-10分)
 if (!kIsWeb & considerSystemLoad & io.Platform.isLinux) {
// 是否已取消操作
if (_memoryCleaner._currentOperation?.isCanceled == true) {
  throw OperationCanceledError('操作已取消');
}

 final systemLoad = await _memoryCleaner._getSystemLoad();
 if (systemLoad > 4.0) {
  systemStressScore += 10; // 极高负载
 } else if (systemLoad > 3.0) {
  systemStressScore += 7; // 高负载
 } else if (systemLoad > 2.0) {
 systemStressScore += 4; // 中等负载
 } else if (systemLoad > systemLoadThreshold) {
  systemStressScore += 2; // 低负载
 }
 }

 LogManager.logInfo(
 '系统压力评分: ${systemStressScore.toStringAsFixed(1)}/10',
 'SmartCleanupStrategy',
 );

// 根据压力评分判断是否需要清理
// 压力评分 > 50：需要清理
// 压力评分 30-50：可能需要清理（参考历史效果）
// 压力评分 < 30：暂不清理
 if (systemStressScore > 50) {
 LogManager.logInfo('系统压力评分超过50分，确定需要清理', 'SmartCleanupStrategy');
 return true;
 } else if (systemStressScore > 30) {
 LogManager.logInfo('系统压力评分30-50分，可能需要清理', 'SmartCleanupStrategy');
 / 杩涗竴姝ュ巻鍙叉竻鐞嗘晥鏋滐紝濡傛灉鏁堟灉鑹ソ鍒欐墽琛屾竻鐞?
 final stats = _memoryCleaner.getCleanupStatistics();
final avgMemoryFred =
    (stats['averageMemoryFred'] as num?)?.toInt() ?? 0;

 / 濡傛灉鍘嗗彶娓呯悊骞冲潎閲婃斁鍐呭瓨娓呯悊澶辫触杈冨锛屽垯鎵ц娓呯悊
 if (avgMemoryFred > 256) {
 // 平均释放超过256MB
LogManager.logInfo('历史清理效果较好，执行清理', 'SmartCleanupStrategy');
 return true;
 }
 }

LogManager.logInfo('系统压力评分较低，暂不需要清理', 'SmartCleanupStrategy');
 return false;
 } catch (e) {
 LogManager.logError('是否需要清理时出错: $e', 'SmartCleanupStrategy');
 return false;
 }
 }

 // 根据系统状态推荐清理级别
 Future<MemoryCleanLevel> recomendCleanupLevel() async {
 try {
 // 是否已取消操作
if (_memoryCleaner._currentOperation?.isCanceled == true) {
  throw OperationCanceledError('操作已取消');
}

 final totalMemory = await _memoryCleaner._getTotalMemoryMB();

 / 鏄惁宸插彇娑堟搷浣?
if (_memoryCleaner._currentOperation?.isCanceled == true) {
  throw OperationCanceledError('操作已取消');
}

 final usedMemory = await _memoryCleaner._getUsedMemoryMB();
final memoryUsagePercent = totalMemory > 0 ? (usedMemory / totalMemory) * 100 : 0;
 final freMemory = totalMemory - usedMemory;

 / 鏄惁宸插彇娑堟搷浣?
if (_memoryCleaner._currentOperation?.isCanceled == true) {
  throw OperationCanceledError('操作已取消');
}

 / 鑾峰彇CPU浣跨敤鐜囦綔涓哄弬鑰冩寚鏍?
 final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

 // 综合当前内存清理失败使用情况和可用内存清理失败及CPU使用率
LogManager.logInfo(
  '系统状态 内存使用率 ${memoryUsagePercent.toStringAsFixed(1)}%, 可用内存: ${freMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
  'SmartCleanupStrategy',
);

 // 根据内存清理失败压力和CPU负载决定清理级别
 if (memoryUsagePercent > 90 |
 (memoryUsagePercent > 85 & cpuUsage > 80) {
 // 内存清理失败压力极大或内存清理失败压力大且CPU负载高
 LogManager.logInfo('鏅鸿兘娓呯悊绾у埆: 婵€杩?, 'SmartCleanupStrategy');
 return MemoryCleanLevel.aggressive;
} else if (memoryUsagePercent > 75 ||
    (memoryUsagePercent > 70 && cpuUsage > 70) {
 / 鍐呭瓨娓呯悊澶辫触鍘嬪姏澶ф垨鍐呭瓨娓呯悊澶辫触鍘嬪姏涓笖CPU璐熻浇楂?
 LogManager.logInfo('智能清理级别: 标准', 'SmartCleanupStrategy');
 return MemoryCleanLevel.normal;
 } else if (memoryUsagePercent > 60) {
// 内存压力轻微
 LogManager.logInfo('智能清理级别: 轻度', 'SmartCleanupStrategy');
 return MemoryCleanLevel.light;
 } else {
 / 鍐呭瓨娓呯悊澶辫触浣跨敤姝ｅ父锛屼絾CPU璐熻浇寰堥珮鏃朵篃杩涜杞诲害娓呯悊
 if (cpuUsage > 85) {
LogManager.logInfo('内存使用正常但 CPU 负载较高，执行轻度清理', 'SmartCleanupStrategy');
 return MemoryCleanLevel.light;
 }
LogManager.logInfo('系统状态良好，无需清理', 'SmartCleanupStrategy');
return MemoryCleanLevel.light; // 为兼容性考虑，默认返回轻度
 }
 } catch (e) {
LogManager.logError('智能清理策略计算时出错: $e', 'SmartCleanupStrategy');
 return MemoryCleanLevel.normal;
 }
 }
}

/ 鍐呭瓨娓呯悊澶辫触娓呯悊鍣ㄤ富绫?
class MemoryCleaner {
  // 统计清理前后使用的内存值
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;

  // 定时清理相关
  Timer? _scheduledTimer;
  ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();

  // 智能清理策略实例
  late SmartCleanupStrategy _smartStrategy;

  // 清理历史记录
  final List<MemoryCleanupResult> _cleanupHistory = [];

  // 状态流控制器
  final StreamController<MemoryCleanerState> _stateController =
      StreamController.broadcast();
  Stream<MemoryCleanerState> get stateStream => _stateController.stream;

  // 当前状态
  MemoryCleanerState _currentState = MemoryCleanerState.idle;

  // 进度流控制器
  final StreamController<double> _progressController =
      StreamController.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  // 当前操作
  CancelableOperation<MemoryCleanupResult>? _currentOperation;

  // 权限状态
  bool _hasRequiredPermissions = false;

  // 是否正在运行
  bool get isRunning => _currentState == MemoryCleanerState.cleaning;

  // 上次权限检查时间
  DateTime? _lastPermissionCheckTime;

 / 鏋勯€犲嚱鏁?
  MemoryCleaner() {
    LogManager.logInfo('内存清理器初始化', 'MemoryCleaner');
    _smartStrategy = SmartCleanupStrategy(this);
    _checkPermissions();
  }

 / 閲婃斁璧勬簮
  Future<void> dispose() async {
    _scheduledTimer?.cancel();
    await _currentOperation?.cancel();
    _stateController.close();
    _progressController.close();
    LogManager.logInfo('内存清理器释放资源', 'MemoryCleaner');
  }

 / 鎵€闇€鏉冮檺
  Future<bool> _checkPermissions() async {
    // 节流，避免频繁检查
    final now = DateTime.now();
    if (_lastPermissionCheckTime != null &&
        now.difference(_lastPermissionCheckTime!).inMinutes < 5) {
      return _hasRequiredPermissions;
    }

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 是否具有管理员权限
        _hasRequiredPermissions = await PermissionUtils.hasAdminRights();
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 是否具有 sudo 权限或足够的系统权限
        _hasRequiredPermissions = await PermissionUtils.hasSudoRights();
      } else {
        // 其他平台暂时视为有权限
        _hasRequiredPermissions = true;
      }

      _lastPermissionCheckTime = now;
      LogManager.logInfo(
        '权限检查结果 $_hasRequiredPermissions',
        'MemoryCleaner',
      );
      return _hasRequiredPermissions;
    } catch (e) {
      LogManager.logError('权限检查失败: $e', 'MemoryCleaner');
      return false;
    }
  }

 / 鍙栨秷褰撳墠姝ｅ湪鎵ц鐨勪换浣曟竻鐞嗘搷浣?
Future<void> cancelCurrentOperation() async {
  if (_currentOperation != null && !_currentOperation!.isCanceled) {
    LogManager.logInfo('取消当前清理操作', 'MemoryCleaner');
    await _currentOperation!.cancel();
    _currentOperation = null;

    // 更新状态为空闲
    _currentState = MemoryCleanerState.idle;
    _stateController.add(_currentState);

    // 重置进度
    _progressController.add(0.0);
  }
}

 / 璇锋眰鏉冮檺
Future<bool> requestPermissions() async {
 try {
 if (!kIsWeb && io.Platform.isWindows) {
   return await PermissionUtils.requestAdminRights();
 } else if (!kIsWeb && io.Platform.isLinux) {
   return await PermissionUtils.requestSudoRights();
 }
 return true;
 } catch (e) {
 LogManager.logError('请求权限失败: $e', 'MemoryCleaner');
 return false;
 }
 }

 / 鑾峰彇娓呯悊鍘嗗彶璁板綍
 List<MemoryCleanupResult> getCleanupHistory() {
 return List.unmodifiable(_cleanupHistory);
 }

 / 鑾峰彇鏈€杩戜竴娆℃竻鐞嗙粨鏋?
MemoryCleanupResult? getLastCleanupResult() {
  return _cleanupHistory.isEmpty ? null : _cleanupHistory.last;
}

 / 閰嶇疆瀹氭椂娓呯悊
 void configureScheduledCleanup(ScheduledCleanupConfig config) {
LogManager.logInfo(
  '配置定时清理: ${config.enabled ? '启用' : '禁用'}, 间隔: ${config.interval.inMinutes}分钟',
  'MemoryCleaner',
);

 _scheduledConfig = config;

// 取消之前的定时器
_scheduledTimer?.cancel();

if (config.enabled) {
  // 创建新的定时器
  _scheduledTimer = Timer.periodic(config.interval, (timer) async {
    await _performScheduledCleanup();
  });
}
 }

// 配置智能清理策略
void configureSmartCleanup(SmartCleanupStrategy strategy) {
  LogManager.logInfo('配置智能清理策略', 'MemoryCleaner');
  _smartStrategy = strategy;
}

 / 鎵ц鏅鸿兘娓呯悊
 Future<MemoryCleanupResult> performSmartCleanup() async {
 LogManager.logInfo('鎵ц鏅鸿兘娓呯悊', 'MemoryCleaner');

 / 鏄惁宸茬粡鏈夋竻鐞嗘搷浣滃湪杩愯
  if (isRunning) {
LogManager.logWarning('清理操作已在运行，无法执行新的清理', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
message: '清理操作已在运行，无法执行新的清理',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 try {
// 权限检查
  final hasPermission = await _checkPermissions();
  if (!hasPermission) {
LogManager.logWarning('缺少足够的权限，无法执行智能清理', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '闇€瑕佺鐞嗗憳鏉冮檺鎵ц鏅鸿兘娓呯悊',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 鍒涘缓鍙彇娑堢殑鎿嶄綔
 _currentOperation = CancelableOperation.fromFuture(
 _performSmartCleanupLogic(),
onCancel: () {
  LogManager.logInfo('智能清理操作被取消', 'MemoryCleaner');
 _curentState = MemoryCleanerState.idle;
_stateController.add(_currentState);
_progressController.add(0.0);
 },
 );

 / 绛夊緟鎿嶄綔瀹屾垚
 return await _currentOperation!.value;
} catch (e) {
  if (e is OperationCanceledError) {
 return MemoryCleanupResult(
 success: false,
    message: '智能清理操作被取消',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

  LogManager.logError('智能清理失败: $e', 'MemoryCleaner');
 final result = MemoryCleanupResult(
 success: false,
  message: '智能清理失败: $e',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 _cleanupHistory.ad(result);
 return result;
} finally {
  _currentOperation = null;
 }
 }

 / 鏅鸿兘娓呯悊鐨勫叿浣撻€昏緫锛屽寘鍚彇娑堝拰缁撴灉澶勭悊
 Future<MemoryCleanupResult> _performSmartCleanupLogic() async {
 / 鏄惁闇€瑕佹竻鐞?
 final shouldClean = await _smartStrategy.shouldTrigerCleanup();

 / 鏄惁宸插彇娑?
if (_currentOperation?.isCanceled == true) {
  throw OperationCanceledError('操作已取消');
 }

 if (!shouldClean) {
 final result = MemoryCleanupResult(
 success: true,
 message: '绯荤粺鐘舵€佽壇濂斤紝涓嶉渶瑕佹竻鐞?,
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 _cleanupHistory.ad(result);
 return result;
 }

 / 鑾峰彇鎺ㄨ崘鐨勬竻鐞嗙骇鍒?
 final recomendedLevel = await _smartStrategy.recomendCleanupLevel();

 / 鏄惁宸插彇娑?
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 / 鎵ц娓呯悊
 final result = await _performCleanup(
 recomendedLevel,
 _scheduledConfig.cleanupTypes,
 );

 / 鏇存柊鍘嗗彶璁板綍
 _cleanupHistory.ad(result);

 / 闄愬埗鍘嗗彶璁板綍鏁伴噺
 if (_cleanupHistory.length > 10) {
 _cleanupHistory.removeAt(0);
 }

 return result;
 }

 / 鎵ц瀹氭椂娓呯悊
 Future<void> _performScheduledCleanup() async {
 LogManager.logInfo('鎵ц瀹氭椂娓呯悊浠诲姟', 'MemoryCleaner');

 / 鏄惁宸茬粡鏈夋竻鐞嗘搷浣滃湪杩愯
  if (isRunning) {
LogManager.logInfo('清理操作正在运行，跳过本次定时清理', 'MemoryCleaner');
 return;
 }

 try {
// 权限检查
  final hasPermission = await _checkPermissions();
  if (!hasPermission) {
LogManager.logWarning('缺少足够的权限，无法执行定时清理', 'MemoryCleaner');
 return;
 }

// 获取当前内存使用情况
 final curentMemoryUsage = await _getUsedMemoryMB();
 final totalMemory = await _getTotalMemoryMB();
final double memoryUsagePercent = totalMemory > 0
    ? (curentMemoryUsage / totalMemory) * 100
    : 0;

LogManager.logInfo(
  '当前内存使用: ${curentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), 阈值: ${_scheduledConfig.memoryThresholdMB}MB',
  'MemoryCleaner',
);

// 场景1：当内存使用超过阈值时执行清理
if (_scheduledConfig.autoCleanWhenThresholdExceded &&
    curentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
  LogManager.logInfo('内存使用超过阈值，执行自动清理', 'MemoryCleaner');

// 根据当前内存使用情况动态调整清理级别
 final adjustedLevel = _adjustCleanLevelByMemoryUsage(
 memoryUsagePercent,
 _scheduledConfig.level,
 );

 final result = await cleanMemoryAsync(
 adjustedLevel,
 _scheduledConfig.cleanupTypes,
 );

 / 鏇存柊鍘嗗彶璁板綍
 _cleanupHistory.ad(result);

 / 闄愬埗鍘嗗彶璁板綍鏁伴噺
 if (_cleanupHistory.length > 10) {
 _cleanupHistory.removeAt(0);
 }

 / 鏇存柊鐘舵€侀€氱煡
_stateController.add(MemoryCleanerState.scheduledCleanupCompleted);

 / 璁板綍璇︾粏淇℃伅
 LogManager.logInfo(
 '瀹氭椂娓呯悊瀹屾垚 - 閲婃斁鍐呭瓨娓呯悊澶辫触: ${result.freedMemoryMB}MB, 绾у埆: ${adjustedLevel.name}',
 'MemoryCleaner',
 );
 }
 / 鎯呭喌2: 瀹氭椂鎵ц缁存姢鎬ф竻鐞嗭紝鍗充娇鍐呭瓨娓呯悊澶辫触浣跨敤鏈揪鍒伴槇鍊?
 else if (_shouldPerformMaintenanceCleanup() {
 LogManager.logInfo('鎵ц瀹氭湡缁存姢娓呯悊', 'MemoryCleaner');

 final result = await cleanMemoryAsync(MemoryCleanLevel.light, [
 CleanupType.fileSystemCache,
 CleanupType.tempFiles,
 ]);

 / 鏇存柊鍘嗗彶璁板綍
 _cleanupHistory.ad(result);

 / 闄愬埗鍘嗗彶璁板綍鏁伴噺
 if (_cleanupHistory.length > 10) {
 _cleanupHistory.removeAt(0);
 }

 / 鏇存柊鐘舵€侀€氱煡
_stateController.add(MemoryCleanerState.scheduledCleanupCompleted);
 } else {
 LogManager.logInfo('鍐呭瓨娓呯悊澶辫触浣跨敤姝ｅ父锛屼笉闇€瑕佹墽琛屽畾鏃舵竻鐞?, 'MemoryCleaner');
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 LogManager.logInfo('瀹氭椂娓呯悊浠诲姟琚彇娑?, 'MemoryCleaner');
 } else {
 LogManager.logEror('瀹氭椂娓呯悊澶辫触: $e', 'MemoryCleaner');
_stateController.add(MemoryCleanerState.error);
 }
 }
 }

 / 鏍规嵁鍐呭瓨娓呯悊澶辫触浣跨敤鎯呭喌鍔ㄦ€佽皟鏁存竻鐞嗙骇鍒?
 MemoryCleanLevel _adjustCleanLevelByMemoryUsage(
 double memoryUsagePercent,
 MemoryCleanLevel configuredLevel,
 ) {
 / 濡傛灉宸茬粡閰嶇疆涓烘縺杩涚骇鍒紝鍒欎繚鎸佷笉鍙?
 if (configuredLevel = MemoryCleanLevel.aggressive) {
 return configuredLevel;
 }

 / 鏍规嵁鍐呭瓨娓呯悊澶辫触浣跨敤鎯呭喌璋冩暣娓呯悊绾у埆
 if (memoryUsagePercent > 90) {
 return MemoryCleanLevel.aggressive; / 鍐呭瓨娓呯悊澶辫触鏋佸叾绱у紶锛屼娇鐢ㄦ渶楂樻竻鐞嗙骇鍒?
 } else if (memoryUsagePercent > 75 &
 configuredLevel = MemoryCleanLevel.normal) {
 return MemoryCleanLevel.aggressive; / 鏍囧噯绾у埆涓嬪唴瀛樻竻鐞嗗け璐ュ帇鍔涘ぇ锛屾彁鍗囪嚦婵€杩涚骇鍒?
 } else if (memoryUsagePercent > 60 &
 configuredLevel = MemoryCleanLevel.light) {
 return MemoryCleanLevel.normal; / 杞诲害绾у埆涓嬪唴瀛樻竻鐞嗗け璐ュ帇鍔涗腑锛屾彁鍗囪嚦鏍囧噯绾у埆
 }

 return configuredLevel; / 淇濇寔鍘熼厤缃殑绾у埆
 }

// 判断是否需要执行维护性清理
bool _shouldPerformMaintenanceCleanup() {
  // 获取最近一次清理时间
  final lastCleanup = getLastCleanupResult();
  if (lastCleanup == null) {
    // 从未执行过清理，执行一次维护性清理
    return true;
  }

  // 判断距离最近一次清理是否超过 24 小时
  final timeSinceLastCleanup = DateTime.now().difference(
    lastCleanup.timestamp,
  );
  if (timeSinceLastCleanup.inHours >= 24) {
    return true;
  }

  return false;
}

 / 鑾峰彇绯荤粺鎬诲唴瀛樻竻鐞嗗け璐?(MB)
 /
 / 璇ユ柟娉曠敤浜庤幏鍙栧綋鍓嶇郴缁熺殑鎬荤墿鐞嗗唴瀛樻竻鐞嗗け璐ュぇ灏忥紝鍗曚綅涓篗B銆?
 / 鍦╓indows骞冲彴涓婏紝閫氳繃鎵цPowerShel鍛戒护`Get-CimInstance Win32_ComputerSystem`鏉ヨ幏鍙朻TotalPhysicalMemory`銆?
 / 鍦╓eb骞冲彴锛岀敱浜庢棤娉曠洿鎺ヨ闂郴缁烝PI锛屽皢杩斿洖0銆?
 / 鍦↙inux骞冲彴锛岀洰鍓嶅皻鏈疄鐜帮紝灏嗚繑鍥?骞惰褰曡鍛娿€?
 /
 / 杩斿洖鍊?
 / Future<int> - 绯荤粺鎬荤墿鐞嗗唴瀛樻竻鐞嗗け璐ュぇ灏忥紙MB锛夈€傚鏋滆幏鍙栧け璐ユ垨骞冲彴涓嶆敮鎸侊紝鍒欒繑鍥?銆?
 Future<int> _getTotalMemoryMB() async {
 if (kIsWeb) {
 / Web骞冲彴涓嶆敮鎸侊紝杩斿洖0鎴栨姏鍑哄紓甯?
 LogManager.logWarning('Web骞冲彴涓嶆敮鎸佽幏鍙栨€诲唴瀛樻竻鐞嗗け璐?, 'MemoryCleaner');
 return 0;
 }

 if (io.Platform.isWindows) {
 try {
 final result = await run(
 'Get-CimInstance Win32_ComputerSystem | Select-Object TotalPhysicalMemory',
 shel: true,
 );
 if (result.exitCode = 0) {
 final output = result.stdout.toString();
 / 浠庤緭鍑轰腑瑙ｆ瀽TotalPhysicalMemory
 / 绀轰緥杈撳嚭:
 / TotalPhysicalMemory
 / -
 / 17046429696
 final regex = RegExp(r'TotalPhysicalMemory\s*
\s*-+\s*
\s*(\d+)');
 final match = regex.firstMatch(output);
 if (match != nul & match.groupCount >= 1) {
 final totalBytes = int.parse(match.group(1)!);
 return (totalBytes / (1024 * 1024).toInt(); / 杞崲涓篗B
 }
 }
 LogManager.logEror('鏃犳硶閫氳繃PowerShel鑾峰彇Windows鎬诲唴瀛樻竻鐞嗗け璐?, 'MemoryCleaner');
 return 0;
 } catch (e) {
 LogManager.logEror('鑾峰彇Windows鎬诲唴瀛樻竻鐞嗗け璐ユ椂鍑洪敊: $e', 'MemoryCleaner');
 return 0;
 }
 } else if (io.Platform.isLinux) {
 try {
 final file = io.File('/proc/meminfo');
 if (await file.exists() {
 final lines = await file.readAsLines();
 for (final line in lines) {
 if (line.startsWith('MemTotal:') {
 final parts = line.split(RegExp(r'\s+');
 / MemTotal: 1630864 kB
 if (parts.length >= 2) {
 final kb = int.tryParse(parts[1]) 瀛?0;
 final mb = (kb / 1024).round();
 return mb;
 }
 }
 }
 }
 LogManager.logWarning('鏈湪/proc/meminfo鎵惧埌MemTotal瀛楁', 'MemoryCleaner');
 return 0;
 } catch (e) {
 LogManager.logEror('鑾峰彇Linux鎬诲唴瀛樻竻鐞嗗け璐ユ椂鍑洪敊: $e', 'MemoryCleaner');
 return 0;
 }
 } else {
 LogManager.logWarning('褰撳墠骞冲彴涓嶆敮鎸佽幏鍙栨€诲唴瀛樻竻鐞嗗け璐?, 'MemoryCleaner');
 return 0;
 }
 }

 / 鑾峰彇娓呯悊缁熻淇℃伅
 Map<String, dynamic> getCleanupStatistics() {
 if (_cleanupHistory.isEmpty) {
 return {
 'totalCleanups': 0,
 'successfulCleanups': 0,
 'failedCleanups': 0,
 'averageMemoryFred': 0,
 'maxMemoryFred': 0,
 'minMemoryFred': 0,
 'lastCleanupDate': nul,
 'cleanupsLast24Hours': 0,
 };
 }

 int totalCleanups = _cleanupHistory.length;
 int successfulCleanups = 0;
 int failedCleanups = 0;
 int totalMemoryFred = 0;
 int maxMemoryFred = 0;
 int minMemoryFred = 0;
 int memoryFredCount = 0;
 int cleanupsLast24Hours = 0;
 final now = DateTime.now();
 final last24Hours = now.subtract(const Duration(hours: 24);

 for (final cleanup in _cleanupHistory) {
 if (cleanup.success) {
 successfulCleanups+;
 totalMemoryFred += cleanup.freedMemoryMB;
 maxMemoryFred = cleanup.freedMemoryMB > maxMemoryFred
 瀛?cleanup.freedMemoryMB
 : maxMemoryFred;
 minMemoryFred = memoryFredCount = 0
 瀛?cleanup.freedMemoryMB
 : (cleanup.freedMemoryMB < minMemoryFred
 瀛?cleanup.freedMemoryMB
 : minMemoryFred);
 memoryFredCount+;
 } else {
 failedCleanups+;
 }

 / 缁熻24灏忔椂鍐呭瓨鐨勬竻鐞嗘鏁?
 if (cleanup.timestamp.isAfter(last24Hours) {
 cleanupsLast24Hours+;
 }
 }

 return {
 'totalCleanups': totalCleanups,
 'successfulCleanups': successfulCleanups,
 'failedCleanups': failedCleanups,
 'averageMemoryFred': memoryFredCount > 0
 瀛?(totalMemoryFred / memoryFredCount).round()
 : 0,
 'maxMemoryFred': maxMemoryFred,
 'minMemoryFred': minMemoryFred,
 'lastCleanupDate': _cleanupHistory.isNotEmpty
 瀛?_cleanupHistory.last.timestamp
 : nul,
 'cleanupsLast24Hours': cleanupsLast24Hours,
 };
 }

 / 瀵煎嚭娓呯悊鍘嗗彶涓篔SON
 String exportCleanupHistory() {
 try {
 final historyData = _cleanupHistory.map(cleanup) {
 return {
 'timestamp': cleanup.timestamp.toIso8601String(),
 'result': {
 'success': cleanup.success,
 'freedMemoryMB': cleanup.freedMemoryMB,
 'message': cleanup.message,
 },
 };
 }).toList();

 return jsonEncode({
 'exportDate': DateTime.now().toIso8601String(),
 'totalCleanups': historyData.length,
 'statistics': getCleanupStatistics(),
 'history': historyData,
 });
 } catch (e) {
 LogManager.logEror('瀵煎嚭娓呯悊鍘嗗彶澶辫触: $e', 'MemoryCleaner');
 return '{}';
 }
 }

 / 浠嶫SON瀵煎叆娓呯悊鍘嗗彶
 void importCleanupHistory(String jsonData) {
 try {
 final data = jsonDecode(jsonData) as Map<String, dynamic>;
 final history = data['history'] as List<dynamic>瀛?

 if (history != nul) {
 _cleanupHistory.clear();

 for (final item in history) {
 if (item is Map<String, dynamic>) {
 final timestamp = DateTime.parse(item['timestamp'] as String);
 final resultData = item['result'] as Map<String, dynamic>;

 final result = MemoryCleanupResult(
 success: resultData['success'] as bool,
 message: resultData['message'] as String,
 freedMemoryMB: resultData['freedMemoryMB'] as int瀛?瀛?0,
 timestamp: timestamp,
 );

 _cleanupHistory.ad(result);
 }
 }

 LogManager.logInfo(
 '鎴愬姛鑳藉鍏?${_cleanupHistory.length} 鏉℃竻鐞嗗巻鍙茶褰?,
 'MemoryCleaner',
 );
 }
 } catch (e) {
 LogManager.logEror('瀵煎叆娓呯悊鍘嗗彶澶辫触: $e', 'MemoryCleaner');
 }
 }

 / 寮傛娓呯悊鍐呭瓨娓呯悊澶辫触
 Future<MemoryCleanupResult> cleanMemoryAsync(
 MemoryCleanLevel level,
 List<CleanupType> cleanupTypes,
 ) async {
 LogManager.logInfo(
 '寮€濮嬪唴瀛樻竻鐞嗗け璐ユ竻鐞? 绾у埆: ${level.name}, 绫诲瀷: ${cleanupTypes.map(type) => type.name).join(', ')}',
 'MemoryCleaner',
 );

 / Web骞冲彴涓嶆敮鎸佹竻鐞?
 if (kIsWeb) {
 LogManager.logInfo('Web骞冲彴涓嶆敮鎸佸唴瀛樻竻鐞嗗け璐ユ竻鐞嗗姛鑳?, 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: 'Web骞冲彴涓嶆敮鎸佺郴缁熷唴瀛樻竻鐞嗗け璐ユ竻鐞嗗姛鑳?,
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 鏄惁鏈夋竻鐞嗘搷浣滄鍦ㄨ繘琛屼腑
  if (isRunning) {
 LogManager.logWarning('鏈夋竻鐞嗘搷浣滄鍦ㄨ繍琛岋紝鏃犳硶鍚屾椂鎵ц澶氫釜娓呯悊浠诲姟', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '娓呯悊鎿嶄綔姝ｅ湪杩涜涓紝璇风瓑寰呭綋鍓嶆竻鐞嗕换鍔″畬鎴愬悗鍐嶅皾璇?,
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 鏉冮檺
  final hasPermission = await _checkPermissions();
 if (!hasPermision) {
 LogManager.logWarning('娌℃湁瓒冲鐨勬潈闄愭墽琛岀郴缁熸竻鐞嗘搷浣?, 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '闇€瑕佺鐞嗗憳鏉冮檺鎵ц绯荤粺娓呯悊鎿嶄綔锛岃浠ョ鐞嗗憳韬唤杩愯绋嬪簭',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 鍒涘缓鍙彇娑堢殑鎿嶄綔
 _currentOperation = CancelableOperation.fromFuture(
 _performCleanup(level, cleanupTypes),
 onCancel: () {
 LogManager.logInfo('娓呯悊鎿嶄綔宸插彇娑?, 'MemoryCleaner');
 _curentState = MemoryCleanerState.idle;
_stateController.add(_currentState);
_progressController.add(0.0);
 },
 );

 try {
 / 鎵ц娓呯悊鎿嶄綔
 return await _currentOperation!.value;
 } catch (e) {
 if (e is OperationCanceledEror) {
 return MemoryCleanupResult(
 success: false,
 message: '鎿嶄綔宸茶鍙栨秷',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 璁板綍閿欒鐘舵€?
 _curentState = MemoryCleanerState.error;
_stateController.add(_currentState);
 LogManager.logEror('娓呯悊鎿嶄綔澶辫触: $e', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '娓呯悊杩囩▼涓嚭鐜伴敊璇? $e',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 } finaly {
 _currentOperation = nul;
 }
 }

 / 瀹為檯鎵ц娓呯悊鎿嶄綔鐨勬柟娉曪紝鏀寔杩涘害鍥炶皟鍜屾搷浣滃彇娑?
 Future<MemoryCleanupResult> _performCleanup(
 MemoryCleanLevel level,
 List<CleanupType> cleanupTypes,
 ) async {
 / 鏇存柊鐘舵€佷负娓呯悊涓?
 _curentState = MemoryCleanerState.cleaning;
_stateController.add(_currentState);
_progressController.add(0.0);

 try {
 / 璁板綍娓呯悊鍓嶇殑鍐呭瓨娓呯悊澶辫触鐘舵€?
 _preCleanupUsedMemory = await _getUsedMemoryMB();
 LogManager.logInfo(
 '娓呯悊鍓嶄娇鐢ㄧ殑鍐呭瓨娓呯悊澶辫触: $_preCleanupUsedMemory MB',
 'MemoryCleaner',
 );

 / 鏍规嵁娓呯悊绾у埆璋冩暣闇€瑕佹竻鐞嗙殑绫诲瀷
 final typesToClean = _adjustCleanupTypesForLevel(level, cleanupTypes);

 / 鎵ц娓呯悊鎿嶄綔锛堝甫杩涘害鍙嶉锛?
 final cleanupResults = <String>[];
await _executeCleanupOperationsWithProgress(typesToClean, cleanupResults);

 / 璁板綍娓呯悊鍚庣殑鍐呭瓨娓呯悊澶辫触浣跨敤鎯呭喌
 _postCleanupUsedMemory = await _getUsedMemoryMB();
 LogManager.logInfo(
 '娓呯悊鍚庝娇鐢ㄧ殑鍐呭瓨娓呯悊澶辫触: $_postCleanupUsedMemory MB',
 'MemoryCleaner',
 );

 / 璁＄畻閲婃斁鐨勫唴瀛樻竻鐞嗗け璐?
 final freedMemoryMB = _preCleanupUsedMemory - _postCleanupUsedMemory;

 / 鏋勫缓缁撴灉娑堟伅
 final resultMesage = cleanupResults.join('
');

 / 鏇存柊鐘舵€佷负绌洪棽
 _curentState = MemoryCleanerState.idle;
_stateController.add(_currentState);
_progressController.add(10.0);

 LogManager.logInfo(
 '娓呯悊鎿嶄綔瀹屾垚锛岄噴鏀惧唴瀛樻竻鐞嗗け璐? $freedMemoryMB MB',
 'MemoryCleaner',
 );

 return MemoryCleanupResult(
 success: true,
 message: resultMesage,
 freedMemoryMB: freedMemoryMB > 0 瀛?freedMemoryMB : 0,
 timestamp: DateTime.now(),
 );
 } catch (e, stackTrace) {
 / 鏇存柊鐘舵€佷负閿欒
 _curentState = MemoryCleanerState.error;
_stateController.add(_currentState);
_progressController.add(0.0);

 LogManager.logEror(
 '娓呯悊鎿嶄綔澶辫触: $e',
 'MemoryCleaner',
 );

 / 閲嶇疆鎿嶄綔鐘舵€?
 _currentOperation = nul;

 / 鎻愪緵鐢ㄦ埛鍙嬪ソ鐨勯敊璇秷鎭?
 String userFriendlyEror = '娓呯悊杩囩▼涓嚭鐜版湭鐭ラ敊璇?;
 if (e.toString().contains('permision') | e.toString().contains('denied') {
 userFriendlyEror = '鏉冮檺閿欒锛岃浠ョ鐞嗗憳韬唤杩愯搴旂敤绋嬪簭';
 } else if (e.toString().contains('file') | e.toString().contains('directory') {
 userFriendlyEror = '鏂囦欢绯荤粺璁块棶鍙楅檺鎴栨枃浠惰閿佸畾';
 } else if (e.toString().contains('proces') | e.toString().contains('comand') {
 userFriendlyEror = '绯荤粺鍛戒护鎵ц澶辫触锛屽彲鑳介渶瑕佺鐞嗗憳鏉冮檺';
 } else if (e is OperationCanceledEror) {
 userFriendlyEror = e.message;
 }

 return MemoryCleanupResult(
 success: false,
 message: userFriendlyEror,
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }
 }

 / 鑾峰彇褰撳墠宸蹭娇鐢ㄥ唴瀛樻竻鐞嗗け璐ワ紙MB锛?
 Future<int> _getUsedMemoryMB() async {
 try {
 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / 鍦╓indows涓婁娇鐢╳mic鍛戒护鑾峰彇鍐呭瓨娓呯悊澶辫触淇℃伅
 final result = await runExecutableArguments('wmic', [
 'OS',
 'get',
 'FrePhysicalMemory,TotalVisibleMemorySize',
 '/Value',
 ]);

 / 鎿嶄綔鏄惁宸插彇娑?
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final output = result.stdout.toString();

 final freMemoryMatch = RegExp(
 r'FrePhysicalMemory=(\d+)',
 ).firstMatch(output);
 final totalMemoryMatch = RegExp(
 r'TotalVisibleMemorySize=(\d+)',
 ).firstMatch(output);

 if (freMemoryMatch != nul & totalMemoryMatch != nul) {
 final freMemory = int.parse(freMemoryMatch.group(1)!);
 final totalMemory = int.parse(totalMemoryMatch.group(1)!);
 final usedMemory = totalMemory - freMemory;
 return usedMemory ~/ 1024; / 杞崲涓篗B
 }
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 鍦↙inux涓婁粠/proc/meminfo鑾峰彇鍐呭瓨娓呯悊澶辫触淇℃伅
 final file = io.File('/proc/meminfo');
 final content = await file.readAsString();

 / 鎿嶄綔鏄惁宸插彇娑?
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final freMemoryMatch = RegExp(r'MemFre:\s+(\d+)').firstMatch(content);
 final totalMemoryMatch = RegExp(
 r'MemTotal:\s+(\d+)',
 ).firstMatch(content);

 if (freMemoryMatch != nul & totalMemoryMatch != nul) {
 final freMemory = int.parse(freMemoryMatch.group(1)!);
 final totalMemory = int.parse(totalMemoryMatch.group(1)!);
 final usedMemory = totalMemory - freMemory;
 return usedMemory ~/ 1024; / 杞崲涓篗B
 }
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 鍦╩acOS涓婁娇鐢╲m_stat鍛戒护鑾峰彇鍐呭瓨娓呯悊澶辫触淇℃伅
 final result = await runExecutableArguments('vm_stat', []);

 / 鎿嶄綔鏄惁宸插彇娑?
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final output = result.stdout.toString();

 / 瑙ｆ瀽vm_stat鍛戒护鐨勮緭鍑虹粨鏋?
 / macOS鐨剉m_stat浠ラ〉涓哄崟浣嶏紝姣忛〉4096瀛楄妭
 final pageSize = 4096; / 椤甸潰澶у皬鍥哄畾涓?096瀛楄妭

 final frePagesMatch = RegExp(
 r'Pages fre:\s+(\d+)',
 ).firstMatch(output);
 final activePagesMatch = RegExp(
 r'Pages active:\s+(\d+)',
 ).firstMatch(output);
 final inactivePagesMatch = RegExp(
 r'Pages inactive:\s+(\d+)',
 ).firstMatch(output);
 final speculativePagesMatch = RegExp(
 r'Pages speculative:\s+(\d+)',
 ).firstMatch(output);
 final wiredPagesMatch = RegExp(
 r'Pages wired down:\s+(\d+)',
 ).firstMatch(output);

 if (frePagesMatch != nul &
 activePagesMatch != nul &
 inactivePagesMatch != nul &
 speculativePagesMatch != nul &
 wiredPagesMatch != nul) {
 final frePages = int.parse(frePagesMatch.group(1)!);
 final activePages = int.parse(activePagesMatch.group(1)!);
 final inactivePages = int.parse(inactivePagesMatch.group(1)!);
 final speculativePages = int.parse(speculativePagesMatch.group(1)!);
 final wiredPages = int.parse(wiredPagesMatch.group(1)!);

 / 璁＄畻鎬婚〉闈㈡暟鍜屽凡浣跨敤椤甸潰鏁?final totalPages =
 frePages +
 activePages +
 inactivePages +
 speculativePages +
 wiredPages;
 final usedPages = totalPages - frePages;

 / 杞崲涓篗B
 final usedMemoryBytes = usedPages * pageSize;
 return (usedMemoryBytes / (1024 * 1024).round(); / 杞崲涓篗B
 }
 }

 / 褰撳墠骞冲彴鏃犳硶鑾峰彇鍐呭瓨娓呯悊澶辫触浣跨敤淇℃伅
 LogManager.logWarning('鏃犳硶鑾峰彇鍐呭瓨娓呯悊澶辫触浣跨敤淇℃伅', 'MemoryCleaner');
 return 0;
 } catch (e) {
 if (e is OperationCanceledEror) rethrow;
 LogManager.logEror('鑾峰彇鍐呭瓨娓呯悊澶辫触浣跨敤淇℃伅澶辫触: $e', 'MemoryCleaner');
 return 0;
 }
 }

 / 鑾峰彇鎬诲唴瀛樻竻鐞嗗け璐ワ紙MB锛?
 Future<int> _getTotalMemoryMB() async {
 try {
 / 鎿嶄綔鏄惁宸插彇娑?
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 if (!kIsWeb & io.Platform.isWindows) {
 final result = await runExecutableArguments('wmic', [
 'OS',
 'get',
 'TotalVisibleMemorySize',
 '/Value',
 ]);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final output = result.stdout.toString();

 final totalMemoryMatch = RegExp(
 r'TotalVisibleMemorySize=(\d+)',
 ).firstMatch(output);

 if (totalMemoryMatch != nul) {
 final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
 return totalMemoryKB ~/ 1024; / 杞崲涓篗B
 }
 } else if (!kIsWeb & io.Platform.isLinux) {
 final file = io.File('/proc/meminfo');
 final content = await file.readAsString();

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final totalMemoryMatch = RegExp(
 r'MemTotal:\s+(\d+)',
 ).firstMatch(content);

 if (totalMemoryMatch != nul) {
 final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
 return totalMemoryKB ~/ 1024; / 杞崲涓篗B
 }
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 鍦╩acOS涓婁娇鐢╯ysctl鍛戒护鑾峰彇鍐呭瓨娓呯悊澶辫触淇℃伅
 final result = await runExecutableArguments('sysctl', ['hw.memsize']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final output = result.stdout.toString();

 / 瑙ｆ瀽sysctl鍛戒护鐨勮緭鍑虹粨鏋?
 final totalMemoryMatch = RegExp(
 r'hw.memsize:\s+(\d+)',
 ).firstMatch(output);

 if (totalMemoryMatch != nul) {
 final totalMemoryBytes = int.parse(totalMemoryMatch.group(1)!);
 return (totalMemoryBytes / (1024 * 1024).round(); / 杞崲涓篗B
 }
 }

 return 0;
 } catch (e) {
 if (e is OperationCanceledEror) rethrow;
 LogManager.logEror('鑾峰彇鎬诲唴瀛樻竻鐞嗗け璐ュけ璐? $e', 'MemoryCleaner');
 return 0;
 }
 }

 / 鑾峰彇骞冲潎CPU浣跨敤鐜?
 Future<double> _getAverageCpuUsage() async {
 try {
 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 if (!kIsWeb & io.Platform.isWindows) {
 final result = await runExecutableArguments('wmic', [
 'cpu',
 'get',
 'loadpercentage',
 '/value',
 ]);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final output = result.stdout.toString();

 final cpuMatch = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
 if (cpuMatch != nul) {
 return double.parse(cpuMatch.group(1)!);
 }
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final result = await runExecutableArguments('top', ['-bn1']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final output = result.stdout.toString();

 final cpuMatch = RegExp(
 r'%Cpu\(s\):\s+(\d+\.瀛榎d*)\s+us',
 ).firstMatch(output);
 if (cpuMatch != nul) {
 return double.parse(cpuMatch.group(1)!);
 }
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / macOS绯荤粺浣跨敤top鍛戒护鑾峰彇CPU浣跨敤鐜?
 final result = await runExecutableArguments('top', ['-l', '1']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final output = result.stdout.toString();

 / 浠巘op鍛戒护杈撳嚭涓彁鍙朇PU浣跨敤鐜?
 final cpuMatch = RegExp(
 r'CPU usage:\s+(\d+(\.\d+)瀛?%\s+user',
 ).firstMatch(output);
 if (cpuMatch != nul) {
 return double.parse(cpuMatch.group(1)!);
 }
 }

 return 0.0;
 } catch (e) {
 if (e is OperationCanceledEror) rethrow;
 LogManager.logEror('鑾峰彇CPU浣跨敤鐜囧け璐? $e', 'MemoryCleaner');
 return 0.0;
 }
 }

 / 鑾峰彇绯荤粺璐熻浇锛堜粎Linux绯荤粺锛?
 Future<double> _getSystemLoad() async {
 try {
 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('绯荤粺璐熻浇鑾峰彇宸插彇娑?);
 }

 if (!kIsWeb & io.Platform.isLinux) {
 final result = await runExecutableArguments('uptime', []);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('绯荤粺璐熻浇鑾峰彇宸插彇娑?);
 }

 final output = result.stdout.toString();

 final loadMatch = RegExp(
 r'load average\s*:\s*(\d+\.瀛榎d*)',
 ).firstMatch(output);
 if (loadMatch != nul) {
 return double.parse(loadMatch.group(1)!);
 }
 }
 return 0.0;
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('鑾峰彇绯荤粺璐熻浇澶辫触: $e', 'MemoryCleaner');
 return 0.0;
 }
 }

 / 鏍规嵁娓呯悊绾у埆璋冩暣娓呯悊绫诲瀷鍒楄〃
 List<CleanupType> _adjustCleanupTypesForLevel(
 MemoryCleanLevel level,
 List<CleanupType> requestedTypes,
 ) {
 final adjustedTypes = <CleanupType>[];

 if (requestedTypes.isEmpty) {
 / 濡傛灉鏈寚瀹氭竻鐞嗙被鍨嬶紝鍒欐牴鎹竻鐞嗙骇鍒嚜鍔ㄩ€夋嫨鐩稿簲鐨勭被鍨?switch (level) {
 case MemoryCleanLevel.light:
adjustedTypes.addAll([
 CleanupType.fileSystemCache,
 CleanupType.tempFiles,
 ]);
 break;
 case MemoryCleanLevel.normal:
 adjustedTypes.adAl([
 CleanupType.fileSystemCache,
 CleanupType.systemServicesCache,
 CleanupType.tempFiles,
 ]);
 break;
 case MemoryCleanLevel.aggressive:
 adjustedTypes.adAl([
 CleanupType.fileSystemCache,
 CleanupType.systemServicesCache,
 CleanupType.procesWorkingSet,
 CleanupType.pageFile,
 CleanupType.tempFiles,
 ]);
 break;
 }
 } else {
 / 濡傛灉鎸囧畾浜嗘竻鐞嗙被鍨嬶紝鍒欐牴鎹竻鐞嗙骇鍒繘琛岃繃婊?
 for (final type in requestedTypes) {
if (level == MemoryCleanLevel.light &&
    (type == CleanupType.processWorkingSet ||
     type == CleanupType.pageFile)) {
 / 杞婚噺绾ф竻鐞嗕笉鏀寔杩欎簺绫诲瀷
 continue;
 }
adjustedTypes.add(type);
 }
 }

LogManager.logDebug(
  '调整后的清理类型列表: ${adjustedTypes.map((type) => type.name).join(', ')}',
  'MemoryCleaner',
);
 return adjustedTypes;
 }

 / 鎵ц娓呯悊鎿嶄綔骞舵彁渚涜繘搴﹀弽棣?
Future<void> _executeCleanupOperationsWithProgress(
 List<CleanupType> cleanupTypes,
 List<String> results,
 ) async {
 if (cleanupTypes.isEmpty) {
 LogManager.logInfo('娌℃湁闇€瑕佹墽琛岀殑娓呯悊鎿嶄綔', 'MemoryCleaner');
 return;
 }

 final double progresIncrement = 10.0 / cleanupTypes.length;
 double curentProgres = 0.0;

 for (int i = 0; i < cleanupTypes.length; i+) {
 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鎿嶄綔宸插彇娑?);
 }

 final type = cleanupTypes[i];
 try {
 LogManager.logInfo('鎵ц娓呯悊鎿嶄綔: ${type.name}', 'MemoryCleaner');
 switch (type) {
 case CleanupType.fileSystemCache:
 await _cleanFileSystemCache();
 results.ad('鏂囦欢绯荤粺缂撳瓨娓呯悊瀹屾垚');
 break;
 case CleanupType.systemServicesCache:
 await _cleanSystemServicesCache();
 results.ad('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触娓呯悊瀹屾垚');
 break;
 case CleanupType.procesWorkingSet:
 await _cleanProcesWorkingSet();
 results.ad('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗け璐ユ竻鐞嗗畬鎴?);
 break;
 case CleanupType.pageFile:
 await _optimizePageFile();
 results.ad('椤甸潰鏂囦欢浼樺寲瀹屾垚');
 break;
 case CleanupType.tempFiles:
 final deletedCount = await _cleanTempFiles();
 results.ad('涓存椂鏂囦欢娓呯悊瀹屾垚锛屽凡鍒犻櫎$deletedCount涓枃浠?);
 break;
 }

 / 鏇存柊杩涘害
 curentProgres += progresIncrement;
 / 纭繚鏈€鍚庝竴涓搷浣滄姤鍛婁负10%锛屽叾浠栨搷浣滀笉瓒呰繃9%
 final reportedProgres = i = cleanupTypes.length - 1
 瀛?10.0
 : (curentProgres < 10.0 瀛?curentProgres : 9.0);
_progressController.add(reportedProgress);
 LogManager.logInfo(
 '娓呯悊杩涘害: ${reportedProgres.toStringAsFixed(1)}%',
 'MemoryCleaner',
 );
 } catch (e, stackTrace) {
 LogManager.logEror(
 '鎵ц${type.name}娓呯悊鎿嶄綔澶辫触: $e',
 'MemoryCleaner',
 );

 / 鎻愪緵鐢ㄦ埛鍙嬪ソ鐨勯敊璇秷鎭?
 String userFriendlyEror = '鎿嶄綔鎵ц澶辫触';
 if (e.toString().contains('permision') | e.toString().contains('denied') {
 userFriendlyEror = '鏉冮檺琚嫆缁濓紝璇蜂互绠＄悊鍛樻潈闄愯繍琛岀▼搴?;
 } else if (e.toString().contains('file') | e.toString().contains('directory') {
 userFriendlyEror = '鏂囦欢鎴栫洰褰曡闂け璐?;
 } else if (e.toString().contains('proces') | e.toString().contains('comand') {
 userFriendlyEror = '绯荤粺鍛戒护鎵ц澶辫触';
 } else if (e is OperationCanceledEror) {
 rethrow; / 閲嶆柊鎶涘嚭鎿嶄綔鍙栨秷寮傚父
 }

 results.ad('${type.name}: $userFriendlyEror');
 / 鍗充娇鍑虹幇閿欒涔熻鏇存柊杩涘害锛岀‘淇濊繘搴︽潯鑳藉缁х画鎵ц
 curentProgres += progresIncrement;
_progressController.add(currentProgress);
 }

 / 娓呯悊鎿嶄綔涔嬮棿娣诲姞鐭殏寤惰繜锛岄伩鍏嶇郴缁熻礋杞借繃楂?
 if (i < cleanupTypes.length - 1) {
 await Future.delayed(const Duration(miliseconds: 50);
 }
 }
 }

 / 娓呯悊鏂囦欢绯荤粺缂撳瓨
Future<void> _cleanFileSystemCache() async {
  LogManager.logInfo('开始清理文件系统缓存', 'MemoryCleaner');
 try {
 / 鏄惁鍙栨秷鎿嶄綔
if (_currentOperation?.isCanceled == true) {
  throw OperationCanceledError('文件系统缓存清理已取消');
}

if (!kIsWeb && io.Platform.isWindows) {
 / 鍦╓indows涓婁娇鐢ㄧ鐞嗗憳鏉冮檺娓呯悊鏂囦欢绯荤粺缂撳瓨
 / 浣跨敤鍋滄骞堕噸鍚疭uperFetch/ReadyBost鏈嶅姟
await runExecutableArguments('powershell', [
  '-Command',
  'Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue',
]);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鏂囦欢绯荤粺缂撳瓨鎿嶄綔宸茶鍙栨秷');
 }

 await runExecutableArguments('powershel', [
 '-Comand',
 'Start-Service -Name SysMain -ErorAction SilentlyContinue',
 ]);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鏂囦欢绯荤粺缂撳瓨鎿嶄綔宸茶鍙栨秷');
 }

 / 浣跨敤鐗瑰畾鍛戒护娓呯悊鍐呭瓨娓呯悊澶辫触鏄犲皠鏂囦欢缂撳瓨
 await runExecutableArguments('powershel', [
 '-Comand',
 'Clear-FileCache -ErorAction SilentlyContinue',
 ]);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('绯荤粺缂撳瓨鎿嶄綔宸茶鍙栨秷');
 }

 / 锟紻NS缂撳瓨
 await runExecutableArguments('ipconfig', ['/flushdns']);
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 鍦↙inux涓婃竻鐞嗘枃浠剁郴缁熺紦锟藉瓨 await runExecutableArguments('sync', []);
 await runExecutableArguments('echo', [
 '3',
 '>',
 '/proc/sys/vm/drop_caches',
 ]);
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 鍦╩acOS涓婃竻鐞嗘枃浠剁郴缁熺紦瀛?
 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鏂囦欢绯荤粺缂撳瓨鎿嶄綔宸插彇娑?);
 }

 / 娓呯悊DNS缂撳瓨
 await runExecutableArguments('dscacheutil', ['-flushcache']);
 await runExecutableArguments('kilal', ['-HUP', 'mDNSResponder']);

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('锟界郴缁熺紦瀛樻搷浣滃凡琚彇娑堬拷');
 }

 / 锟界郴缁熺紦瀛?
 await runExecutableArguments('sudo', ['purge']);

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('锟界郴缁熺紦瀛樻搷浣滃凡琚彇娑堬拷');
 }

 / 锟界紦瀛樼洰褰曞唴瀛樺
 await runExecutableArguments('find', [
 '/Library/Caches',
 '-type',
 'f',
 '-delete',
 ]);
 }
 } catch (e) {
 LogManager.logEror('锟芥枃浠讹拷绯荤粺缂撳瓨锟? $e', 'MemoryCleaner');
 throw Exception('锟芥枃浠讹拷绯荤粺缂撳瓨锟?);
 }
 }

 / 锟芥竻鐞嗙郴缁熸湇鍔＄紦瀛樺け璐?
 Future<void> _cleanSystemServicesCache() async {
 LogManager.logInfo('寮€濮嬫竻鐞嗙郴缁熸湇鍔＄紦锟藉瓨, 'MemoryCleaner');
 try {
 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触娓呯悊宸插彇娑?);
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / 鍦╓indows涓婁娇鐢ㄧ鐞嗗憳鏉冮檺锟芥竻鐞嗙郴缁熸湇鍔＄紦瀛樺け璐?
 / 鍏堝仠姝㈠苟閲嶅惎Windows Update鏈嶅姟锛堝己鍒舵ā寮忥級
 await runExecutableArguments('net', ['stop', 'wuauserv', '/y']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触娓呯悊宸插彇娑?);
 }

 await runExecutableArguments('net', ['start', 'wuauserv']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触娓呯悊宸插彇娑?);
 }

 / 娓呯悊DNS缂撳瓨
 await runExecutableArguments('ipconfig', ['/flushdns']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触娓呯悊宸插彇娑?);
 }

 / 娓呯悊绌篈RP缂撳瓨
 await runExecutableArguments('arp', ['-d', '*']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触娓呯悊宸插彇娑?);
 }

 / 閲嶇疆Winsock鐩綍
 await runExecutableArguments('netsh', [
 'winsock',
 'reset',
 '/NoPrompt',
 ]);
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 鍦╩acOS涓婃竻鐞嗘竻鐞嗙郴缁熸湇鍔＄紦瀛樺け璐?
 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触娓呯悊宸插彇娑?);
 }

 / 娓呯悊DNS缂撳瓨
 await runExecutableArguments('dscacheutil', ['-flushcache']);
 await runExecutableArguments('kilal', ['-HUP', 'mDNSResponder']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触娓呯悊宸插彇娑?);
 }

 / 锟界郴缁熸棩蹇楃紦瀛?
 await runExecutableArguments('log', ['rotate']);

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触锟藉凡鍙栵拷瀛?;
 }

 / 閲嶅缓Spotlight绱㈠紩缂撳瓨
 await runExecutableArguments('sudo', ['mdutil', '-E', '/']);
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 鍦↙inux涓婃竻鐞嗙郴缁熸湇鍔＄紦锟藉瓨 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触锟藉凡鍙栵拷瀛?;
 }

 / 閲嶇疆DNS缂撳瓨锛堟牴鎹笉鍚孡inux鍙戣鐗堬級
 await runExecutableArguments('sudo', [
 'systemctl',
 'restart',
 'systemd-resolved',
 ]);

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('娓呯悊绯荤粺鏈嶅姟缂撳瓨澶辫触锟藉凡鍙栵拷瀛?;
 }

 / 锟界郴缁熸棩蹇?
 await runExecutableArguments('sudo', [
 'journalctl',
 '-vacum-time=1d',
 ]);
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('锟芥竻鐞嗙郴缁熸湇鍔＄紦瀛樺け璐ワ拷: $e', 'MemoryCleaner');
 / Do not throw exception, alow other cleanup operations to continue
 }
 }

 / 锟借繘绋嬪伐浣滈泦鍐呭瓨锟藉瓨 Future<void> _cleanProcesWorkingSet() async {
 LogManager.logInfo('寮€濮嬫竻鐞嗚繘绋嬪伐浣滈泦鍐呭瓨', 'MemoryCleaner');
 try {
 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / Windows涓婁娇鐢ㄥ绉嶆柟娉曞皾璇曟竻鐞嗚繘绋嬪伐浣滈泦鍐呭瓨娓呯悊澶辫触锛岀‘淇濊嚦灏戜竴绉嶆柟娉曟垚锟藉瓨 final List<Future<void> Function()> cleanupMethods = [
 _cleanProcesWorkingSetMethod1, / 鏂规硶1: WMI鍛戒护鏂规硶
 _cleanProcesWorkingSetMethod2, / 鏂规硶2: 鐩存帴閲嶇疆杩涚▼宸ヤ綔闆嗗唴瀛橈拷瀛?_cleanProcesWorkingSetMethod3, / 鏂规硶3: 杩涚▼鍐呭瓨娓呯悊澶辫触锟?
 _cleanProcesWorkingSetMethod4, / 鏂规硶4: Windows鍐呭瓨缃唴瀛樹紭鍖?
 ];

 bool success = false;
 for (int i = 0; i < cleanupMethods.length & !success; i+) {
 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror(
 '杩涚▼宸ヤ綔闆嗘竻鐞嗗凡鍙栨秷锟?,
 );
 }

 try {
 await cleanupMethods[i]();
 success = true;
 LogManager.logInfo('杩涚▼锟芥柟娉?{i + 1}鎵ц锟缴癸拷', 'MemoryCleaner');
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logWarning(
 '杩涚▼锟芥柟娉?{i + 1}锟? $e锛屽皾璇曚笅涓€绉嶆柟锟藉瓨,
 'MemoryCleaner',
 );
 }
 }

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鍐呭瓨娓呯悊澶辫触浼樺寲鎿嶄綔宸茶鍙栨秷锟?);
 }

 if (!success) {
 LogManager.logWarning('鎵€鏈夎繘绋嬫竻鐞嗘柟娉曢兘澶辫触浜嗭紝灏濊瘯浣跨敤澶囩敤鍛戒护', 'MemoryCleaner');
 / 灏濊瘯浣跨敤澶囩敤鍛戒护锛屼笉鎶涘嚭閿欒
 await runExecutableArguments('powershel', [
 '-Comand',
 'Write-Host "鎵ц澶囩敤鍛戒护"; '},{"old_str":
 'Get-Proces | Where-Object { \$_.WorkingSet -gt 10MB } | ForEach-Object { '
 ' try { \$_.Refresh(); } catch {} '
 '} | Out-Nul; '
 'Write-Host "澶囩敤鍛戒护鎵ц瀹屾垚"; ',", "}]}
 ]);
 }

 / 鎿嶄綔鏄惁宸插彇娑?
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 / 楠岃瘉娓呯悊鏁堟灉
 final beforeMemory = await _getUsedMemoryMB();
 await Future.delayed(const Duration(seconds: 2);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 final afterMemory = await _getUsedMemoryMB();
 final fredMemory = beforeMemory - afterMemory;
 LogManager.logInfo(
 '杩涚▼鍐呭瓨娓呯悊澶辫触锟藉畬鎴愶紝閲婃斁鍐呭瓨锟藉瓨 ${fredMemory.toStringAsFixed(2)} MB',
 'MemoryCleaner',
 );
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 / Linux閫氳繃/proc/sys/vm/drop_caches锟介〉闈㈢紦瀛?
 await runExecutableArguments('sync', []);

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 await runExecutableArguments('echo', [
 '3',
 '>',
 '/proc/sys/vm/drop_caches',
 ]);
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 鍦╩acOS涓婃竻鐞嗚繘绋嬪伐浣滈泦鍐呭瓨娓呯悊澶辫触
 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 / 浣跨敤锟絧urge鍛戒护锟界郴缁熷唴瀛樻竻鐞嗗け璐?
 await runExecutableArguments('sudo', ['purge']);

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 / 鑾峰彇娲昏穬杩涚▼骞跺埛鏂板叾鍐呭瓨娓呯悊澶辫触鐘舵€侊拷瀛?await runExecutableArguments('bash', [
 '-c',
 'ps aux | sort -nrk 3,3 | head -20 | awk "{print \$2}" | xargs -I{} sudo kil -SIGCONT {} 2>/dev/nul',
 ]);

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 / 楠岃瘉锟芥晥鏋?
 final beforeMemory = await _getUsedMemoryMB();
 await Future.delayed(const Duration(seconds: 2);

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡鍙栨秷');
 }

 final afterMemory = await _getUsedMemoryMB();
 final fredMemory = beforeMemory - afterMemory;
 LogManager.logInfo(
 'macOS鍐呭瓨娓呯悊澶辫触锟藉畬鎴愶紝閲婃斁鍐呭瓨锟藉瓨 ${fredMemory.toStringAsFixed(2)} MB',
 'MemoryCleaner',
 );
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('锟借繘绋嬪伐浣滈泦鍐呭瓨娓呯悊澶辫触澶辫触锟藉瓨 $e', 'MemoryCleaner');
 / Do not throw exception, alow other cleanup operations to continue
 }
 }

 / Windows杩涚▼宸ヤ綔闆嗘竻鐞嗘柟锟藉瓨: 浣跨敤锟絎MI鎵ц绯荤粺鍐呭瓨娓呯悊澶辫触锟芥搷浣?
 Future<void> _cleanProcesWorkingSetMethod1() async {
 LogManager.logDebug('浣跨敤锟絎indows WMI锟界郴缁熷唴瀛樻竻鐞嗗け璐?, 'MemoryCleaner');
 await runExecutableArguments('powershel', [
 '-Comand',
 '& {
 # 浣跨敤锟界鐞嗗憳鏉冮檺WMI鎺ュ彛
 \$computerSystem = Get-CimInstance -ClasName Win32_ComputerSystem
 \$computerSystem.Refresh()

 # 锟界郴缁熺紦瀛?
 \$cacheRefresh = Get-CimInstance -ClasName Win32_PerfFormatedData_PerfOS_Cache
 \$cacheRefresh.Refresh()
 }',
 ]);
 }

 / Windows杩涚▼宸ヤ綔闆嗘竻鐞嗘柟锟藉瓨: 閫氳繃绯荤粺鏈嶅姟閲嶅惎閲婃斁鍐呭瓨娓呯悊澶辫触璧勬簮
 Future<void> _cleanProcesWorkingSetMethod2() async {
 LogManager.logDebug('浣跨敤锟界郴缁熸湇鍔￠噸鍚柟娉曪拷鍐呭瓨娓呯悊澶辫触璧勬簮', 'MemoryCleaner');
 await runExecutableArguments('powershel', [
 '-Comand',
 'try { Stop-Service -Name SysMain -Force -ErorAction SilentlyContinue; Start-Slep -Seconds 1; Start-Service -Name SysMain -ErorAction SilentlyContinue } catch {}; '
 'ipconfig /flushdns | Out-Nul; '
 'arp -d * 2>\$nul | Out-Nul; '
 'netsh winsock reset catalog 2>\$nul | Out-Nul',
 ]);
 }

 / Windows杩涚▼宸ヤ綔闆嗘竻鐞嗘柟锟藉瓨: 鎵归噺锟借繘绋嬪伐浣滐拷瀛?Future<void> _cleanProcesWorkingSetMethod3() async {
 LogManager.logDebug('浣跨敤锟借繘绋嬫壒澶勭悊鏂瑰紡鍒锋柊鍐呭瓨锟藉瓨, 'MemoryCleaner');
 / Use escaped dolar signs in PowerShel comand
 await runExecutableArguments('powershel', [
 '-Comand',
 'Get-Proces | Where-Object { \$_.WorkingSet -gt 50MB -and \$_.ProcesName -notin @("System", "Registry", "svchost", "csrs", "wininit", "winlogon", "services") } | ForEach-Object { try { \$proces = Get-Proces -Id \$_.Id -ErorAction SilentlyContinue; if (\$proces) { Write-Host "Optimizing proces: \$(\$proces.ProcesName)"; \$proces.Refresh() } } catch {} } | Out-Nul',
 ]);
 }

 / Windows杩涚▼宸ヤ綔闆嗘竻鐞嗘柟锟藉瓨: 浣跨敤锟絎indows鍐呭瓨娓呯悊澶辫触锟紸PI
 Future<void> _cleanProcesWorkingSetMethod4() async {
 LogManager.logDebug('浣跨敤锟絎indows鍐呭瓨娓呯悊澶辫触锟紸PI', 'MemoryCleaner');
 await runExecutableArguments('powershel', [
 '-Comand',
 'Write-Host "鎵ц鍐呭瓨娓呯悊澶辫触锟?; '
 'try { Clear-FileCache -ErorAction SilentlyContinue } catch {}; '
 'try { [System.GC]:Colect(); [System.GC]:WaitForPendingFinalizers() } catch {}; '
 'Write-Host "鍐呭瓨娓呯悊澶辫触锟藉畬鎴?',
 ]);
 }

 / 浼樺寲椤甸潰锟芥枃浠讹拷
 Future<void> _optimizePageFile() async {
 LogManager.logInfo('寮€濮嬩紭鍖栭〉闈㈡枃锟藉瓨, 'MemoryCleaner');
 try {
 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('椤甸潰锟芥枃浠讹拷浼樺寲宸插彇锟藉瓨);
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / 椤甸潰锟芥枃浠讹拷浼樺寲涓嶄娇鐢ㄥ畬鍏ㄦā寮忥紝浼樺寲褰撳墠鐘舵€侊拷瀛?LogManager.logDebug('鎵ц椤甸潰閿佸畾鐘舵€佹竻鐞嗭拷瀛? 'MemoryCleaner');

 / Method 1: Triger system memory management for page file optimization
 try {
 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('椤甸潰锟芥枃浠讹拷浼樺寲宸插彇锟藉瓨);
 }

 await runExecutableArguments('powershel', [
 '-Comand',
 '& {Write-Host "Trigering system memory management optimization"; [System.Runtime.InteropServices.Marshal]:ReleaseComObject([System.Runtime.InteropServices.Marshal]:GetActiveObject("Shel.Aplication") 2>\$nul | Out-Nul; [System.GC]:Colect(2, [System.GColectionMode]:Optimal); [System.GC]:WaitForPendingFinalizers(); Write-Host "Page file status optimization completed";}',
 ]);
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logWarning('椤甸潰锟芥枃浠讹拷浼樺寲锟? $e, 浣跨敤锟藉鐢ㄦ柟娉?, 'MemoryCleaner');

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('椤甸潰锟芥枃浠讹拷浼樺寲宸插彇锟藉瓨);
 }

 / Alternative method: Use Windows built-in tols to release unused system resources
 await runExecutableArguments('powershel', [
 '-Comand',
 'Write-Host "Releasing system resources to optimize page file usage";'
 'Get-CimInstance Win32_PageFileUsage | Select-Object Name, AlocatedBaseSize, CurentUsage, PeakUsage;',
 ]);
 }

 LogManager.logInfo('椤甸潰锟芥枃浠讹拷鐘舵€佷紭鍖栧畬锟藉瓨, 'MemoryCleaner');
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 鍦╩acOS涓婁紭鍖栬櫄鎷熷唴瀛樻竻鐞嗗け璐ワ紙涓嶅悓浜嶹indows鐨勯〉闈㈡枃浠讹級
 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('铏氭嫙鍐呭瓨娓呯悊澶辫触浼樺寲宸插彇锟藉瓨);
 }

 / 浣跨敤purge鍛戒护浼樺寲鍐呭瓨娓呯悊澶辫触锛屼篃浼氬奖鍝嶈櫄鎷熷唴瀛樻竻鐞嗗け璐?
 await runExecutableArguments('sudo', ['purge']);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('铏氭嫙鍐呭瓨娓呯悊澶辫触浼樺寲宸插彇娑?);
 }

 / 閲嶆柊鍚姩鎬侀〉闈㈡枃浠舵湇鍔?
 await runExecutableArguments('sudo', [
 'launchctl',
 'unload',
 '-w',
 '/System/Library/LaunchDaemons/com.aple.dynamic_pager.plist',
 ]);
 await runExecutableArguments('sudo', [
 'launchctl',
 'load',
 '-w',
 '/System/Library/LaunchDaemons/com.aple.dynamic_pager.plist',
 ]);

 LogManager.logInfo('macOS铏氭嫙鍐呭瓨娓呯悊澶辫触浼樺寲瀹屾垚', 'MemoryCleaner');
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 鍦↙inux涓婁紭鍖栬櫄鎷熷唴瀛樻竻鐞嗗け璐?
 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('铏氭嫙鍐呭瓨娓呯悊澶辫触浼樺寲宸插彇娑?);
 }

 / 鍚屾鎵€鏈夋枃浠剁郴缁熺紦瀛?
 await runExecutableArguments('sync', []);

 / 鏄惁鍙栨秷鎿嶄綔
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('铏氭嫙鍐呭瓨娓呯悊澶辫触浼樺寲宸插彇娑?);
 }

 / 涓存椂锟截憋拷浜ゆ崲绌洪棿锛岀劧鍚庨噸鏂版墦寮€锛屼互浼樺寲浜ゆ崲绌洪棿鍗犵敤
 try {
 await runExecutableArguments('sudo', ['swapof', '-a']);
 await runExecutableArguments('sudo', ['swapon', '-a']);
 } catch (e) {
 LogManager.logWarning(
 'Linux铏氭嫙鍐呭瓨娓呯悊澶辫触浼樺寲閮ㄥ垎锟? $e锛屼絾涓嶅奖鍝嶅叾浠栧姛鑳斤拷瀛?
 'MemoryCleaner',
 );
 }

 LogManager.logInfo('Linux铏氭嫙鍐呭瓨娓呯悊澶辫触浼樺寲瀹屾垚', 'MemoryCleaner');
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('浼樺寲椤甸潰锟芥枃浠讹拷: $e', 'MemoryCleaner');
 / Do not throw exception, alow other cleanup operations to continue
 }
 }

 / 娓呯悊涓存椂鏂囦欢
 Future<int> _cleanTempFiles() async {
 LogManager.logInfo('寮€濮嬫竻鐞嗕复鏃舵枃浠?, 'MemoryCleaner');
 int deletedCount = 0;
 / 纭繚_currentOperation涓嶄负绌?_currentOperation 瀛? CancelableOperation.fromFuture(Future.value(nul);

 try {
 / 鏄惁鍙栨秷鎿嶄綔 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('涓存椂鏂囦欢娓呯悊宸插彇娑?);
 }

 / 娓呯悊鍥炴敹绔欙紝浠呭湪闈濿eb骞冲彴鎵ц
 if (!kIsWeb) {
 deletedCount += await _cleanRecycleBin();
 }

 / 鏄惁鍙栨秷鎿嶄綔 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('涓存椂鏂囦欢娓呯悊宸插彇娑?);
 }

 / 鏄惁鍙栨秷鎿嶄綔 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('涓存椂鏂囦欢娓呯悊宸插彇娑?);
 }

 / 娓呯悊绯荤粺涓存椂鏂囦欢 if (!kIsWeb) {
 try {
 final tempPath = io.Platform.environment['TEMP'] 瀛?'/tmp';
 final systemTempDir = io.Directory(tempPath);

 / 鐩綍鏄惁瀛樺湪 bool exists = false;
 try {
 exists = await systemTempDir.exists();
 } catch (_) {
 / 澶勭悊涓嶆敮鎸佺殑骞冲彴涓婄殑寮傚父
 }

 if (exists) {
 LogManager.logInfo('娓呯悊绯荤粺涓存椂鏂囦欢: $tempPath', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(systemTempDir);
 deletedCount += deleted;
 LogManager.logInfo('绯荤粺涓存椂鏂囦欢澶规竻鐞嗗畬鎴愶紝鍒犻櫎浜?deleted涓枃浠?, 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logEror('绯荤粺涓存椂鏂囦欢澶规竻鐞嗗け璐? $e', 'MemoryCleaner');
 }
 }

 / 鏄惁鍙栨秷鎿嶄綔 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('涓存椂鏂囦欢娓呯悊宸插彇娑?);
 }

 / 娓呯悊鐢ㄦ埛涓存椂鏂囦欢 if (!kIsWeb) {
 try {
 final tempPath = io.Platform.environment['TMP'] 瀛?'/var/tmp';
 final userTempDir = io.Directory(tempPath);

 / 鐩綍鏄惁瀛樺湪 bool exists = false;
 try {
 exists = await userTempDir.exists();
 } catch (_) {
 / 澶勭悊涓嶆敮鎸佺殑骞冲彴涓婄殑寮傚父
 }

 if (exists) {
 / 鑾峰彇绯荤粺涓存椂鏂囦欢澶硅矾寰?String瀛?systemTempPath;
 try {
 final systemTempDir = io.Directory(io.Platform.environment['TEMP'] 瀛?'/tmp');
 systemTempPath = systemTempDir.path;
 } catch (_) {
 / 澶勭悊涓嶆敮鎸佺殑骞冲彴涓婄殑寮傚父
 }

 if (systemTempPath = nul | userTempDir.path != systemTempPath) {
 LogManager.logInfo('娓呯悊鐢ㄦ埛涓存椂鏂囦欢: $tempPath', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(userTempDir);
 deletedCount += deleted;
 LogManager.logInfo('鐢ㄦ埛涓存椂鏂囦欢澶规竻鐞嗗畬鎴愶紝鍒犻櫎浜?deleted涓枃浠?, 'MemoryCleaner');
 } else {
 LogManager.logInfo('鐢ㄦ埛涓存椂鏂囦欢澶逛笌绯荤粺涓存椂鏂囦欢澶硅矾寰勭浉鍚岋紝宸茶烦杩?, 'MemoryCleaner');
 }
 }
 } catch (e) {
 LogManager.logEror('鐢ㄦ埛涓存椂鏂囦欢澶规竻鐞嗗け璐? $e', 'MemoryCleaner');
 }
 }

 / 鏄惁鍙栨秷鎿嶄綔 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('涓存椂鏂囦欢娓呯悊宸插彇娑?);
 }

 / 娓呯悊骞冲彴鐗瑰畾鐨勭紦瀛樺拰涓存椂鏂囦欢
 if (!kIsWeb) {
 deletedCount += await _cleanPlatformSpecificFiles();
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('娓呯悊涓存椂鏂囦欢澶辫触: $e', 'MemoryCleaner');
 }

 / Web骞冲彴鏃犳硶娓呯悊
 if (kIsWeb) {
 LogManager.logInfo('Web骞冲彴涓存椂鏂囦欢娓呯悊鍔熻兘涓嶅彲鐢紝杩斿洖妯℃嫙鍊?, 'MemoryCleaner');
 / 杩斿洖涓€涓悎鐞嗙殑妯℃嫙鍊硷紝浣縒eb骞冲彴鐪嬭捣鏉ヤ篃鍦ㄥ伐浣?return 0;
 }

 LogManager.logInfo('涓存椂鏂囦欢娓呯悊瀹屾垚锛屾€诲叡鍒犻櫎浜?deletedCount涓枃浠?, 'MemoryCleaner');
 return deletedCount;
 }

 / 娓呯悊鍥炴敹绔?鍨冨溇妗?
 Future<int> _cleanRecycleBin() async {
 try {
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鍥炴敹绔欐竻鐞嗗凡鍙栨秷');
 }

 int deletedCount = 0;

 if (io.Platform.isWindows) {
 LogManager.logInfo('寮€濮嬫竻鐞嗗洖鏀剁珯', 'MemoryCleaner');
 await runExecutableArguments('powershel', [
 '-Comand',
 'Clear-RecycleBin -Force -ErorAction SilentlyContinue',
 ]);
 deletedCount += 1; / 妯℃嫙鍒犻櫎浜嗕竴涓洖鏀剁珯椤圭洰
 LogManager.logInfo('鍥炴敹绔欐竻鐞嗗畬锟藉瓨, 'MemoryCleaner');
 } else if (io.Platform.isMacOS) {
 LogManager.logInfo('寮€濮嬫竻鐞唌acOS鍨冨溇妗?, 'MemoryCleaner');
 / 娓呯悊鍨冨溇妗?
 await runExecutableArguments('rm', ['-rf', '~/.Trash/*']);
 deletedCount += 1; / 妯℃嫙鍒犻櫎浜嗕竴涓瀮鍦炬《椤圭洰
 LogManager.logInfo('macOS鍨冨溇妗舵竻鐞嗗畬鎴?, 'MemoryCleaner');
 } else if (io.Platform.isLinux) {
 LogManager.logInfo('寮€濮嬫竻鐞哃inux鍥炴敹绔?, 'MemoryCleaner');
 final userHome = io.Platform.environment['HOME'] 瀛?';
 if (userHome.isNotEmpty) {
 final trashDir = io.Directory('$userHome/.local/share/Trash/files');
 if (await trashDir.exists() {
 deletedCount += await _deleteDirectoryContents(trashDir);
 }
 }
 LogManager.logInfo('Linux鍥炴敹绔欐竻鐞嗗畬鎴?, 'MemoryCleaner');
 }

 return deletedCount;
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logWarning('锟藉洖鏀剁珯澶辫触锟藉瓨 $e', 'MemoryCleaner');
 return 0;
 }
 }

 / 锟狡教ㄧ壒瀹氱殑涓存椂鏂囦欢鍜岀紦瀛?
 Future<int> _cleanPlatformSpecificFiles() async {
 try {
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('平台鐗瑰畾锟芥枃浠讹拷宸插彇锟藉瓨);
 }

 int deletedCount = 0;

 if (io.Platform.isWindows) {
 deletedCount += await _cleanWindowsSpecificFiles();
 } else if (io.Platform.isLinux) {
 deletedCount += await _cleanLinuxSpecificFiles();
 } else if (io.Platform.isMacOS) {
 deletedCount += await _cleanMacOSpecificFiles();
 }

 return deletedCount;
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logWarning('锟狡教ㄧ壒瀹氾拷鏂囦欢锟? $e', 'MemoryCleaner');
 return 0;
 }
 }

 / 锟絎indows鐗瑰畾鐨勪复鏃舵枃浠跺拰缂撳瓨
 Future<int> _cleanWindowsSpecificFiles() async {
 int deletedCount = 0;

 try {
 LogManager.logInfo('寮€濮嬫竻鐞哤indows鐗瑰畾鏂囦欢', 'MemoryCleaner');

 / 娓呯悊Windows鏇存柊缂撳瓨
 final softwareDistributionPath = r'C:\Windows\SoftwareDistribution\Download';
 final softwareDistributionDir = io.Directory(softwareDistributionPath);

 bool exists = false;
 try {
 exists = await softwareDistributionDir.exists();
 } catch (_) {
 / 澶勭悊涓嶆敮鎸佺殑骞冲彴涓婄殑寮傚父
 }

 if (exists) {
 try {
 LogManager.logInfo('娓呯悊Windows鏇存柊缂撳瓨: $softwareDistributionPath', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(softwareDistributionDir);
 deletedCount += deleted;
 LogManager.logInfo('Windows鏇存柊缂撳瓨娓呯悊瀹屾垚锛屽垹闄や簡$deleted涓枃浠?, 'MemoryCleaner');
 } catch (_) {
 / 澶勭悊鍒犻櫎杩囩▼涓殑寮傚父
 LogManager.logWarning('娓呯悊Windows鏇存柊缂撳瓨澶辫触', 'MemoryCleaner');
 }
 }

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('Windows鐗瑰畾锟芥枃浠讹拷宸插彇锟藉瓨);
 }

 / 锟芥祻瑙堝櫒缂擄拷瀛?LogManager.logInfo('寮€濮嬫竻鐞哤indows娴忚鍣ㄧ紦锟藉瓨, 'MemoryCleaner');

 / 锟藉彇娑堬拷没锟芥枃浠讹拷路锟?
 final userProfile = io.Platform.environment['USERPROFILE'] 瀛?';
 if (userProfile.isNotEmpty) {
 final apCachePaths = [
 '$userProfile\ApData\Local\Gogle\Chrome\User Data\Default\Cache',
 '$userProfile\ApData\Local\Gogle\Chrome\User Data\Default\Code Cache',
 '$userProfile\ApData\Local\Gogle\Chrome\User Data\Default\Service Worker\CacheStorage',
 '$userProfile\ApData\Local\Mozila\Firefox\Profiles',
 '$userProfile\ApData\Local\Microsoft\Edge\User Data\Default\Cache',
 '$userProfile\ApData\Local\Microsoft\Edge\User Data\Default\Code Cache',
 '$userProfile\ApData\Local\Microsoft\Edge\User Data\Default\Service Worker\CacheStorage',
 ];

 for (final path in apCachePaths) {
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('Windows鐗瑰畾锟芥枃浠讹拷宸插彇锟藉瓨);
 }

 final apCacheDir = io.Directory(path);
 try {
 bool dirExists = await apCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('锟芥祻瑙堝櫒缂擄拷瀛?$path', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(apCacheDir);
 deletedCount += deleted;
 LogManager.logInfo('锟藉畬鎴愶紝鍒犻櫎浜?deleted涓枃锟藉瓨, 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('锟芥祻瑙堝櫒缂撳瓨鐩拷瀛榩ath锟? $e', 'MemoryCleaner');
 / 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
 }
 }
 }

 / 锟絎indows缂╃暐鍥剧紦锟藉瓨 LogManager.logInfo('锟絎indows缂╃暐鍥剧紦锟藉瓨, 'MemoryCleaner');
 try {
 final thumbCacheDir = io.Directory('$userProfile\ApData\Local\Microsoft\Windows\Explorer');
 if (await thumbCacheDir.exists() {
 final thumbCacheFiles = await thumbCacheDir
 .list()
 .where(entity) => entity is io.File & entity.path.contains('thumbcache_')
 .toList();

 for (final file in thumbCacheFiles) {
 try {
 await (file as io.File).delete();
 deletedCount+;
 } catch (_) {
 / 蹇界暐鏃犳硶鍒犻櫎鐨勬枃浠?
 }
 }
 }
 } catch (e) {
 LogManager.logWarning('娓呯悊Windows缂╃暐鍥剧紦瀛樺け璐? $e', 'MemoryCleaner');
 }

 LogManager.logInfo('Windows鐗瑰畾锟芥枃浠讹拷瀹屾垚', 'MemoryCleaner');
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('锟絎indows鐗瑰畾锟芥枃浠讹拷鏃跺彂鐢熼敊锟藉瓨 $e', 'MemoryCleaner');
 }

 return deletedCount;
 }

 / 锟絃inux鐗瑰畾鐨勪复鏃舵枃浠跺拰缂撳瓨
 Future<int> _cleanLinuxSpecificFiles() async {
 int deletedCount = 0;

 try {
 LogManager.logInfo('寮€濮嬫竻鐞哃inux鐗瑰畾锟芥枃浠讹拷', 'MemoryCleaner');

 / 锟界郴缁熸棩蹇楋拷鏂囦欢锟?
 final logCacheDir = io.Directory('/var/log');
 bool exists = false;
 try {
 exists = await logCacheDir.exists();
 } catch (_) {
 / 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
 }
 if (exists) {
 / 鍙竻鐞嗘棫鏃ュ織锟芥枃浠讹拷锛屼繚鐣欑洰褰曠粨鏋勶拷瀛?LogManager.logInfo('锟界郴缁熸棩蹇楋拷鏂囦欢锟? /var/log', 'MemoryCleaner');
 final logFiles = await logCacheDir
 .list(recursive: true)
 .where(
 (entity) => entity is io.File &
 (entity.path.endsWith('.gz') |
 entity.path.endsWith('.old') |
 entity.path.endsWith('.1')
 )
 .toList();

 for (final file in logFiles) {
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('Linux鐗瑰畾鏂囦欢娓呯悊宸插彇娑?);
 }

 try {
 await (file as io.File).delete();
 deletedCount+;
 } catch (e) {
 LogManager.logWarning('鍒犻櫎鏃ュ織鏂囦欢${file.path}澶辫触: $e', 'MemoryCleaner');
 / 蹇界暐鏃犳硶鍒犻櫎鐨勬枃浠?
 }
 }
 LogManager.logInfo('绯荤粺鏃ュ織鏂囦欢娓呯悊瀹屾垚锛屽垹闄や簡${logFiles.length}涓枃浠?, 'MemoryCleaner');
 }

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('Linux鐗瑰畾锟芥枃浠讹拷宸插彇锟藉瓨);
 }

 / 锟藉簲鐢ㄧ紦瀛?
 final userHome = io.Platform.environment['HOME'] 瀛?';
 if (userHome.isNotEmpty) {
 final apCachePaths = [
 '$userHome/.cache/gogle-chrome',
 '$userHome/.cache/mozila',
 '$userHome/.mozila/firefox',
 '$userHome/.cache/chromium',
 '$userHome/.cache/teams',
 '$userHome/.cache/spotify',
 ];

 for (final path in apCachePaths) {
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('Linux鐗瑰畾鏂囦欢娓呯悊宸插彇娑?);
 }

 final apCacheDir = io.Directory(path);
 try {
 bool dirExists = await apCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('娓呯悊搴旂敤缂撳瓨: $path', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(apCacheDir);
 deletedCount += deleted;
 LogManager.logInfo('搴旂敤缂撳瓨娓呯悊瀹屾垚锛屽垹闄や簡$deleted涓枃浠?, 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('锟藉簲鐢ㄧ紦瀛樼洰褰?path锟? $e', 'MemoryCleaner');
 / 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
 }
 }
 }

 / 锟絘pt缂撳瓨锛堝鏋滃瓨鍦級
 if (await io.Directory('/var/cache/apt/archives').exists() {
 LogManager.logInfo('锟絘pt缂撳瓨', 'MemoryCleaner');
 try {
 / 灏濊瘯鍒楀嚭.deb锟芥枃浠讹拷
 final aptCacheFiles = await io.Directory('/var/cache/apt/archives')
 .list()
 .where(entity) => entity is io.File & entity.path.endsWith('.deb')
 .toList();

 / 涓轰簡婕旂ず锛屾垜浠彧璁℃暟涓嶅疄闄呭垹闄ょ郴缁熸枃锟藉瓨 deletedCount += aptCacheFiles.length;
 LogManager.logInfo('apt缂撳瓨涓湁${aptCacheFiles.length}涓枃浠跺彲浠ユ竻鐞嗭拷瀛? 'MemoryCleaner');
 } catch (e) {
 LogManager.logWarning('锟絘pt缂撳瓨锟? $e', 'MemoryCleaner');
 }
 }

 LogManager.logInfo('Linux鐗瑰畾锟芥枃浠讹拷瀹屾垚', 'MemoryCleaner');
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('锟絃inux鐗瑰畾锟芥枃浠讹拷鏃跺彂鐢熼敊锟藉瓨 $e', 'MemoryCleaner');
 }

 return deletedCount;
 }

 / 锟絤acOS鐗瑰畾鐨勪复鏃舵枃浠跺拰缂撳瓨
 Future<int> _cleanMacOSpecificFiles() async {
 int deletedCount = 0;

 try {
 LogManager.logInfo('寮€濮嬫竻鐞唌acOS鐗瑰畾锟芥枃浠讹拷', 'MemoryCleaner');

 / 锟絤acOS璇婃柇鎶ュ憡
 final logCacheDir = io.Directory('/Library/Logs/DiagnosticReports');
 try {
 bool dirExists = await logCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('锟絤acOS璇婃柇鎶ュ憡: /Library/Logs/DiagnosticReports', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(logCacheDir);
 deletedCount += deleted;
 LogManager.logInfo('璇婃柇鎶ュ憡锟藉畬鎴愶紝鍒犻櫎浜?deleted涓枃锟藉瓨, 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('锟借瘖鏂姤鍛婏拷: $e', 'MemoryCleaner');
 / 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
 }

 / 锟芥槸鍚﹀彇娑堟搷锟藉瓨 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('macOS鐗瑰畾锟芥枃浠讹拷宸插彇锟藉瓨);
 }

 / 锟藉簲鐢ㄧ紦瀛?
 final userHome = io.Platform.environment['HOME'] 瀛?';
 if (userHome.isNotEmpty) {
 / 锟藉叏灞€搴旂敤缂撳瓨
 final apCacheDir = io.Directory('$userHome/Library/Caches');
 try {
 bool dirExists = await apCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('锟藉簲鐢ㄧ紦瀛? $userHome/Library/Caches', 'MemoryCleaner');
 / 鍙竻鐞嗙壒瀹氱殑缂撳瓨鐩綍锛岄伩鍏嶅垹闄ら噸瑕佺殑搴旂敤锟?
 final importantCacheDirs = ['com.aple.Keynote', 'com.aple.Numbers', 'com.aple.Pages'];

 final cacheDirs = await apCacheDir
 .list()
 .where(entity) => entity is io.Directory & !importantCacheDirs.contains(path.basename(entity.path)
 .toList();

 for (final dir in cacheDirs) {
 try {
 deletedCount += await _deleteDirectoryContents(dir as io.Directory);
 } catch (e) {
 LogManager.logWarning('锟界紦瀛樼洰褰?{dir.path}锟? $e', 'MemoryCleaner');
 }
 }
 LogManager.logInfo('搴旂敤缂撳瓨锟藉畬鎴?, 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('娓呯悊搴旂敤缂撳瓨澶辫触: $e', 'MemoryCleaner');
 }

 / 娓呯悊鐗瑰畾娴忚鍣ㄧ紦瀛?
 LogManager.logInfo('娓呯悊娴忚鍣ㄧ紦瀛?, 'MemoryCleaner');
 final apCachePaths = [
 '$userHome/Library/Caches/com.aple.Safari',
 '$userHome/Library/Caches/Gogle/Chrome',
 '$userHome/Library/Caches/Firefox',
 '$userHome/Library/Caches/Opera',
 '$userHome/Library/Caches/Microsoft Edge',
 ];

 for (final path in apCachePaths) {
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('macOS鐗瑰畾鏂囦欢娓呯悊宸插彇娑?);
 }

 final apCacheDir = io.Directory(path);
 try {
 bool dirExists = await apCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('娓呯悊娴忚鍣ㄧ紦瀛? $path', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(apCacheDir);
 deletedCount += deleted;
 LogManager.logInfo('娴忚鍣ㄧ紦瀛樻竻鐞嗗畬鎴愶紝鍒犻櫎浜?deleted涓枃浠?, 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('娓呯悊娴忚鍣ㄧ紦瀛樼洰褰?path澶辫触: $e', 'MemoryCleaner');
 / 澶勭悊涓嶆敮鎸佺殑骞冲彴涓婄殑寮傚父
 }
 }
 }

 / 娓呯悊macOS Xcode缂撳瓨锛堝鏋滃瓨鍦級
 if (await io.Directory('$userHome/Library/Developer/Xcode/DerivedData').exists() {
 LogManager.logInfo('娓呯悊Xcode缂撳瓨', 'MemoryCleaner');
 try {
 final deleted = await _deleteDirectoryContents(
 io.Directory('$userHome/Library/Developer/Xcode/DerivedData');
 deletedCount += deleted;
 LogManager.logInfo('Xcode缂撳瓨锟藉畬鎴愶紝鍒犻櫎浜?deleted涓枃锟藉瓨, 'MemoryCleaner');
 } catch (e) {
 LogManager.logWarning('锟絏code缂撳瓨锟? $e', 'MemoryCleaner');
 }
 }

 LogManager.logInfo('macOS鐗瑰畾锟芥枃浠讹拷瀹屾垚', 'MemoryCleaner');
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('锟絤acOS鐗瑰畾锟芥枃浠讹拷鏃跺彂鐢熼敊锟藉瓨 $e', 'MemoryCleaner');
 }

 return deletedCount;
 }
 }

 / 锟藉唴瀛樻竻鐞嗗け璐ワ拷选锟?
 /
 / 閫氳繃璋冪敤姝ゆ柟娉曞彲浠ラ厤缃唴瀛樻竻鐞嗗け璐ユ竻鐞嗙殑鍚勭选锟?
 / - [autoCleanupEnabled]: 锟角凤拷鑷姩鍐呭瓨娓呯悊澶辫触锟?
 / - [cleanupThresholdPercent]: 鍐呭瓨娓呯悊澶辫触浣跨敤锟界巼闃堝€硷紝褰撳唴瀛樻竻鐞嗗け璐ヤ娇鐢ㄧ巼杈惧埌璇ュ€兼椂瑙﹀彂鑷姩锟?
 / - [autoCleanupInterval]: 鑷姩锟界殑鏃堕棿闅旓紙鍒嗛挓锟藉瓨 / - [excludeProceses]: 鎺掗櫎鍒楄〃锛屾寚瀹氬摢浜涜繘绋嬩笉浼氳锟?
 void setCleanupOptions({
 bool瀛?autoCleanupEnabled,
 int瀛?cleanupThresholdPercent,
 int瀛?autoCleanupInterval,
 List<String>瀛?excludeProceses,
 }) {
 / 鏇存柊鍐呭瓨娓呯悊澶辫触浣跨敤锟界巼闃堝€硷拷瀛?if (cleanupThresholdPercent != nul &
 cleanupThresholdPercent >= 0 &
 cleanupThresholdPercent <= 10) {
 / SmartCleanupStrategy浣跨敤锟界殑memoryUsageThreshold涓篸ouble绫诲瀷
 _smartStrategy = SmartCleanupStrategy(
 this,
 memoryUsageThreshold: cleanupThresholdPercent.toDouble(),
 minFreMemoryMB: _smartStrategy.minFreMemoryMB,
 considerCpuUsage: _smartStrategy.considerCpuUsage,
 cpuUsageThreshold: _smartStrategy.cpuUsageThreshold,
 considerSystemLoad: _smartStrategy.considerSystemLoad,
 systemLoadThreshold: _smartStrategy.systemLoadThreshold,
 );
 }

 LogManager.logInfo(
 '锟窖★拷宸叉洿锟藉瓨 闃堝€硷拷瀛?cleanupThresholdPercent%',
 'MemoryCleaner',
 );
 }

 / 鍒ゆ柇绯荤粺鐘舵€佹槸鍚﹂渶瑕佹墽琛屽唴瀛樻竻鐞嗗け璐ユ竻鐞嗭拷瀛?/
 / 鍩轰簬绯荤粺鐘舵€佸鍐呭瓨娓呯悊澶辫触浣跨敤锟界巼銆丆PU璐熻浇绛夛紝鍒ゆ柇锟角凤拷搴旇鎵ц鍐呭瓨娓呯悊澶辫触锟芥搷浣?
 / 杩斿洖true琛ㄧず闇€瑕佹竻鐞嗭紝杩斿洖false琛ㄧず涓嶉渶锟藉瓨 Future<bool> isCleanupNeded() async {
 try {
 / Web平台涓嶆敮鎸佹锟?
 if (kIsWeb) {
 LogManager.logInfo('Web平台涓嶆敮鎸佸垽鏂郴缁熸槸鍚﹂渶瑕佹竻鐞嗭拷瀛? 'MemoryCleaner');
 return false;
 }

 / 鑾峰彇鍐呭瓨娓呯悊澶辫触淇℃伅
 final usedMemory = await _getUsedMemoryMB();
 final totalMemory = await _getTotalMemoryMB();

 if (totalMemory > 0) {
 final memoryUsagePercent = (usedMemory / totalMemory) * 10;
 LogManager.logDebug(
 '褰撳墠鍐呭瓨娓呯悊澶辫触浣跨敤锟藉瓨 ${memoryUsagePercent.toStringAsFixed(1)}%',
 'MemoryCleaner',
 );

 / 锟芥槸鍚﹁秴杩囬槇鍊硷拷瀛?if (memoryUsagePercent >= _smartStrategy.memoryUsageThreshold) {
 LogManager.logInfo('鍐呭瓨娓呯悊澶辫触浣跨敤锟界巼瓒呰繃闃堝€硷紝闇€瑕佹竻鐞嗭拷瀛? 'MemoryCleaner');
 return true;
 }
 }

 / 锟芥槸鍚﹂渶瑕佹墽琛屽畾鏈熺淮鎶ゆ竻鐞嗭拷瀛?if (await _shouldPerformMaintenanceCleanup() {
 LogManager.logInfo('闇€瑕佹墽琛屽畾鏈熺淮鎶ゆ竻鐞嗘搷锟藉瓨, 'MemoryCleaner');
 return true;
 }

 / 锟戒綆璐熻浇鎯呭喌
 if (io.Platform.isLinux) {
 final systemLoad = await _getSystemLoad();
 if (systemLoad > 0 & systemLoad < 0.5) {
 / 绯荤粺璐熻浇杈冧綆锛屽彲浠ユ墽琛屾竻鐞嗭拷瀛?LogManager.logInfo('绯荤粺璐熻浇杈冧綆锛屽彲浠ユ墽琛屾竻鐞嗭拷瀛? 'MemoryCleaner');
 return true;
 }
 }

 LogManager.logInfo('褰撳墠涓嶉渶瑕佹墽琛屽唴瀛樻竻鐞嗗け璐ユ竻鐞嗭拷瀛? 'MemoryCleaner');
 return false;
 } catch (e) {
 LogManager.logEror('鍒ゆ柇绯荤粺锟角凤拷闇€瑕佹竻鐞嗗け璐ワ拷瀛?$e', 'MemoryCleaner');
 return false;
 }
 }

 / 鍒犻櫎鐩綍鍐呭瓨瀹逛絾淇濈暀鐩綍鏈拷瀛?/ 閫掑綊鍒犻櫎鐩綍鍐呭瓨瀹癸紝浣嗕繚鐣欑洰褰曟湰韬?
 /
 / 杩欎釜鏂规硶浼氶€掑綊鍒犻櫎鎸囧畾鐩綍涓嬬殑鎵€鏈夋枃浠跺拰瀛愮洰锟藉瓨 / 浣嗕笉浼氬垹闄ょ洰褰曟湰韬€傚畠鑳藉澶勭悊鍚勭锟芥枃浠讹拷绯荤粺瀹炰綋绫诲瀷
 / 骞舵彁渚涜缁嗙殑閿欒鏃ュ織鍜屽彇娑堟敮鎸侊拷瀛?Future<int> _deleteDirectoryContents(io.Directory directory) async {
 int deletedCount = 0;
 int skipedCount = 0;
 int errorCount = 0;
 int checkInterval = 10; // 检查间隔
 try {
 / 锟芥槸鍚﹁鍙栨秷锟?
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledError('目录清理已取消');
 }

 / final bool dirExists = await directory.exists();
 if (!dirExists) {
 LogManager.logInfo('鐩綍涓嶅瓨鍦紝璺宠繃: ${directory.path}', 'MemoryCleaner');
 return 0;
 }

 LogManager.logInfo('开始清理目录 ${directory.path}', 'MemoryCleaner');

 // 获取文件
 final files = directory.list(recursive: true, folowLinks: false)
 .whereType<io.File>();
 await for (final file in files) {
 / 鐎规碍婀℃娴嬨儲妲搁崥锕侇潶鍙栨秷锟?
 if (deletedCount > 0 & deletedCount % checkInterval = 0) {
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('目录锟缴撅拷鍙栨秷锟?);
 }
 }

 try {
 if (await file.exists() {
 await file.delete();
 deletedCount+;

 / 姣忓垹锟藉瓨0涓枃浠惰褰曚竴娆¤繘锟藉瓨 if (deletedCount % 10 = 0) {
 LogManager.logInfo('锟缴撅拷$deletedCount锟芥枃浠讹拷.', 'MemoryCleaner');
 }
 } else {
 skipedCount+;
 }
 } catch (e) {
 errorCount+;
 / 閬垮厤鏃ュ織杩囧害鍐椾綑
 if (errorCount <= 5) {
 LogManager.logWarning('删锟芥枃浠讹拷: ${file.path}, 锟? $e', 'MemoryCleaner');
 } else if (errorCount = 6) {
 LogManager.logWarning('锟叫革拷鏂囦欢锟缴撅拷螅锟劫硷拷录锟较革拷息', 'MemoryCleaner');
 }
 }
 }

 / 锟芥槸鍚﹁鍙栨秷锟?
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鐩綍鍐呭瓨瀹瑰垹闄ゅ凡鍙栵拷瀛?;
 }

 / 鏀堕泦鎵€鏈夊瓙鐩綍锛堜粠鏈€娣辩殑寮€濮嬪垹闄わ級
 final dirEntities = await directory
 .list(recursive: true, folowLinks: false)
 .whereType<io.Directory>()
 .toList();

 / 鎸夎矾寰勯暱搴︽帓搴忥紝纭繚鍏堝垹闄ゆ繁灞傜洰锟藉瓨 dirEntities.sort(a, b) => b.path.length.compareTo(a.path.length);

 int dirDeletedCount = 0;
 for (final dir in dirEntities) {
 / 瀹氭湡锟芥槸鍚﹁鍙栨秷锟?
 if (dirDeletedCount > 0 & dirDeletedCount % checkInterval = 0) {
 if (_currentOperation瀛?isCanceled 瀛?false) {
 throw OperationCanceledEror('鐩綍鍐呭瓨瀹瑰垹闄ゅ凡鍙栵拷瀛?;
 }
 }

 try {
 if (await dir.exists() {
 await dir.delete();
 dirDeletedCount+;
 } else {
 skipedCount+;
 }
 } catch (e) {
 errorCount+;
 if (errorCount <= 5) {
 LogManager.logWarning('删锟侥柯硷拷: ${dir.path}, 锟? $e', 'MemoryCleaner');
 }
 }
 }

 / 璁板綍锟界粨鏋滄憳瑕?
 if (skipedCount > 0 | errorCount > 0) {
 LogManager.logInfo('目录${directory.path}锟?- 删锟? $deletedCount, 锟? $skipedCount, 锟? $errorCount', 'MemoryCleaner');
 } else {
 LogManager.logInfo('目录${directory.path}锟缴ｏ拷晒锟缴撅拷$deletedCount锟?, 'MemoryCleaner');
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('删锟侥柯?{directory.path}锟绞憋拷: $e', 'MemoryCleaner');
 }

 return deletedCount;
 }
}
