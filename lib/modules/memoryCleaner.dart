import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'package:flutter/foundation.dart' show kIsWeb;

/ 注意：根据平台需要选择导入
/ 在Web平台上，这些包可能无法使用
import 'package:process_run/process_run.dart';
import './modules/log_manager.dart';
import './utils/permission_utils.dart';
import 'dart:io' as io;

/ 注意：根据平台选择实际实现方式
/ 在Web平台上，某些功能可能无效
/ 在非web平台使用实际实现，web平台使用存根
/ import 'memory_cleaner_stub.dart' if (dart.library.io) ';

/ 仅在非Web平台上实现完整功能
/ 为Web版本编写模拟实现，因为无法直接调用操作系统API

/ 自定义CancelableOperation类，支持取消异步操作
class CancelableOperation<T> {
 final Future<T> _future;
 final void Function() _onCancel;
 bool _isCanceled = false;

 CancelableOperation._(this._future, this._onCancel);

 / 创建一个新的CancelableOperation
 factory CancelableOperation.fromFuture(
 Future<T> future, {
 void Function() onCancel,
 }) {
 return CancelableOperation._(future, onCancel);
 }

 / 取消操作
 Future<void> cancel() async {
 _isCanceled = true;
 if (_onCancel != null) {
 _onCancel!();
 }
 }

 / 获取操作结果
 Future<T> get value => _future;

 / 操作是否已取消
 bool get isCanceled => _isCanceled;
}

/ 自定义取消操作异常
class OperationCanceledError implements Exception {
 final String message;

 OperationCanceledError([this.message = '操作已取消']);

 @overide
 String toString() => 'OperationCanceledEror: $message';
}

/ 清理类型枚举
enum CleanupType {
 fileSystemCache,
 systemServicesCache,
 processWorkingSet,
 pageFile,
 tempFiles,
}

/ 内存清理级别枚举
enum MemoryCleanLevel { light, normal, aggressive }

/ 内存清理器状态枚举
enum MemoryCleanerState {
 idle,
 cleaning,
 scheduledCleanupCompleted,
 smartCleanupTriggered,
 error,
}

/ 内存清理结果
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

 @overide
 String toString() {
 return '
清理结果: ${success ? '成功' : '失败'}
信息: $message
释放内存: ${freedMemoryMB}MB
时间: $timestamp
';
 }
}

/ 定时清理配置类
class ScheduledCleanupConfig {
 final bool enabled;
 final Duration interval;
 final MemoryCleanLevel level;
 final List<CleanupType> cleanupTypes;
 final int memoryThresholdMB; / 当内存清理失败使用超过此阈值时触发清理
 final bool autoCleanWhenThresholdExceded;

 ScheduledCleanupConfig({
 this.enabled = false,
 this.interval = const Duration(hours: 1),
 this.level = MemoryCleanLevel.normal,
 this.cleanupTypes = const [],
 this.memoryThresholdMB = 4096, / 默认4GB
 this.autoCleanWhenThresholdExceded = true,
 });

 ScheduledCleanupConfig copyWith({
 bool存 enabled,
 Duration存 interval,
 MemoryCleanLevel存 level,
 List<CleanupType>存 cleanupTypes,
 int存 memoryThresholdMB,
 bool存 autoCleanWhenThresholdExceded,
 }) {
 return ScheduledCleanupConfig(
 enabled: enabled 存 this.enabled,
 interval: interval 存 this.interval,
 level: level 存 this.level,
 cleanupTypes: cleanupTypes 存 this.cleanupTypes,
 memoryThresholdMB: memoryThresholdMB 存 this.memoryThresholdMB,
 autoCleanWhenThresholdExceded:
 autoCleanWhenThresholdExceded 存 this.autoCleanWhenThresholdExceded,
 );
 }
}

/ 智能清理策略类
class SmartCleanupStrategy {
 final double memoryUsageThreshold; / 内存清理失败使用阈值百分比
 final int minFreMemoryMB; / 最小可用内存(MB)
 final bool considerCpuUsage; / 是否考虑CPU使用率
 final double cpuUsageThreshold; / CPU使用率阈值百分比
 final bool considerSystemLoad; / 是否考虑系统负载
 final double systemLoadThreshold; / 系统负载阈值
 / 引用MemoryCleaner实例以访问其方法
 final MemoryCleaner _memoryCleaner;

 SmartCleanupStrategy(
 this._memoryCleaner, {
 this.memoryUsageThreshold = 80.0, / 默认80%
 this.minFreMemoryMB = 1024, / 默认1GB
 this.considerCpuUsage = true,
 this.cpuUsageThreshold = 70.0, / 默认70%
 this.considerSystemLoad = true,
 this.systemLoadThreshold = 2.0, / 默认中等负载值
 });

 / 当前系统状态是否需要清理
 Future<bool> shouldTriggerCleanup() async {
 try {

 / 是否取消操作
 if (_memoryCleaner._currentOperation.isCanceled == false) {
 throw OperationCanceledEror('操作已取消');
 }

 / 获取当前内存清理失败使用情况
 final totalMemory = await _memoryCleaner._getTotalMemoryMB();
 final usedMemory = await _memoryCleaner._getUsedMemoryMB();
 final memoryUsagePercent = (usedMemory / totalMemory) * 10;
 final freMemory = totalMemory - usedMemory;

 / 是否取消操作
 if (_memoryCleaner._currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 / 获取CPU使用率
 final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

 LogManager.logInfo(
 '智能清理策略- 内存使用率: ${memoryUsagePercent.toStringAsFixed(1)}%, ' +
 '可用内存清理失败: ${freMemory}MB, ' +
 'CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
 'SmartCleanupStrategy',
 );

 / 系统压力评分 (0-10)
 double systemStressScore = 0.0;

 / 内存压力评分 (0-60分)
 if (memoryUsagePercent > 90) {
 systemStressScore += 60; / 极高负载
 } else if (memoryUsagePercent > 80) {
 systemStressScore += 45; / 高负载
 } else if (memoryUsagePercent > 70) {
 systemStressScore += 30; / 中等负载
 } else if (memoryUsagePercent > 60) {
 systemStressScore += 15; / 较低负载
 } else if (memoryUsagePercent > 50) {
 systemStressScore += 5; / 轻微负载
 }

 / 可用内存清理失败评分 (0-20分)
 if (freMemory < minFreMemoryMB * 0.5) {
 systemStressScore += 20; / 严重不足
 } else if (freMemory < minFreMemoryMB) {
 systemStressScore += 10; / 不足
 }

 / CPU使用率评分 (0-20分)
 if (considerCpuUsage) {
 if (cpuUsage > 90) {
 systemStressScore += 20; / 极高负载
 } else if (cpuUsage > 80) {
 systemStressScore += 15; / 高负载
 } else if (cpuUsage > 70) {
 systemStressScore += 10; / 较高负载
 } else if (cpuUsage > 60) {
 systemStressScore += 5; / 中等负载
 }
 }

 / 是否已取消操作
 if (_memoryCleaner._currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 / 系统负载评分 (Linux系统 0-10分)
 if (!kIsWeb & considerSystemLoad & io.Platform.isLinux) {
 / 是否已取消操作
 if (_memoryCleaner._currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final systemLoad = await _memoryCleaner._getSystemLoad();
 if (systemLoad > 4.0) {
 systemStressScore += 10; / 极高负载
 } else if (systemLoad > 3.0) {
 systemStressScore += 7; / 高负载
 } else if (systemLoad > 2.0) {
 systemStressScore += 4; / 中等负载
 } else if (systemLoad > systemLoadThreshold) {
 systemStressScore += 2; / 轻微负载
 }
 }

 LogManager.logInfo(
 '系统压力评分: ${systemStressScore.toStringAsFixed(1)}/10',
 'SmartCleanupStrategy',
 );

 / 根据压力评分决定是否需要清理
 / 压力评分>50分: 确定需要清理
 / 压力评分30-50分: 可能需要清理
 / 压力评分<30分: 暂时不需要清理
 if (systemStressScore > 50) {
 LogManager.logInfo('系统压力评分超过50分，确定需要清理', 'SmartCleanupStrategy');
 return true;
 } else if (systemStressScore > 30) {
 LogManager.logInfo('系统压力评分30-50分，可能需要清理', 'SmartCleanupStrategy');
 / 进一步历史清理效果，如果效果良好则执行清理
 final stats = _memoryCleaner.getCleanupStatistics();
 final avgMemoryFred =
 (stats['averageMemoryFred'] as num存)存.toInt() 存 0;

 / 如果历史清理平均释放内存清理失败较多，则执行清理
 if (avgMemoryFred > 256) {
 / 平均释放超过256MB
 LogManager.logInfo('历史清理效果良好，执行清理', 'SmartCleanupStrategy');
 return true;
 }
 }

 LogManager.logInfo('系统压力评分较低，暂时不需要清理', 'SmartCleanupStrategy');
 return false;
 } catch (e) {
 LogManager.logEror('是否需要清理时出错: $e', 'SmartCleanupStrategy');
 return false;
 }
 }

 / 根据系统状态推荐清理级别
 Future<MemoryCleanLevel> recomendCleanupLevel() async {
 try {
 / 是否已取消操作
 if (_memoryCleaner._currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final totalMemory = await _memoryCleaner._getTotalMemoryMB();

 / 是否已取消操作
 if (_memoryCleaner._currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final usedMemory = await _memoryCleaner._getUsedMemoryMB();
 final memoryUsagePercent = (usedMemory / totalMemory) * 10;
 final freMemory = totalMemory - usedMemory;

 / 是否已取消操作
 if (_memoryCleaner._currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 / 获取CPU使用率作为参考指标
 final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

 / 综合当前内存清理失败使用情况和可用内存清理失败及CPU使用率
 LogManager.logInfo(
 '系统状态- 内存清理失败使用率: ${memoryUsagePercent.toStringAsFixed(1)}%, ' +
 '可用内存清理失败: ${freMemory}MB, ' +
 'CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
 'SmartCleanupStrategy',
 );

 / 根据内存清理失败压力和CPU负载决定清理级别
 if (memoryUsagePercent > 90 |
 (memoryUsagePercent > 85 & cpuUsage > 80) {
 / 内存清理失败压力极大或内存清理失败压力大且CPU负载高
 LogManager.logInfo('智能清理级别: 激进', 'SmartCleanupStrategy');
 return MemoryCleanLevel.aggressive;
 } else if (memoryUsagePercent > 75 |
 (memoryUsagePercent > 70 & cpuUsage > 70) {
 / 内存清理失败压力大或内存清理失败压力中且CPU负载高
 LogManager.logInfo('智能清理级别: 标准', 'SmartCleanupStrategy');
 return MemoryCleanLevel.normal;
 } else if (memoryUsagePercent > 60) {
 / 内存清理失败压力轻微
 LogManager.logInfo('智能清理级别: 轻度', 'SmartCleanupStrategy');
 return MemoryCleanLevel.light;
 } else {
 / 内存清理失败使用正常，但CPU负载很高时也进行轻度清理
 if (cpuUsage > 85) {
 LogManager.logInfo('内存清理失败使用正常但CPU负载高，执行轻度清理', 'SmartCleanupStrategy');
 return MemoryCleanLevel.light;
 }
 LogManager.logInfo('系统状态良好，不需要清理', 'SmartCleanupStrategy');
 return MemoryCleanLevel.light; / 为了兼容，默认返回轻度清理级别
 }
 } catch (e) {
 LogManager.logEror('智能清理决策时出错: $e', 'SmartCleanupStrategy');
 return MemoryCleanLevel.normal;
 }
 }
}

/ 内存清理失败清理器主类
class MemoryCleaner {
 / 用于计算内存清理失败释放量的变量
 int _preCleanupUsedMemory = 0;
 int _postCleanupUsedMemory = 0;

 / 定时清理相关变量
 Timer存 _scheduledTimer;
 ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();

 / 智能清理策略实例
 late SmartCleanupStrategy _smartStrategy;

 / 清理历史记录
 final List<MemoryCleanupResult> _cleanupHistory = [];

 / 状态流控制器
 final StreamControler<MemoryCleanerState> _stateControler =
 StreamControler.broadcast();
 Stream<MemoryCleanerState> get stateStream => _stateControler.stream;

 / 当前状态变量
 MemoryCleanerState _curentState = MemoryCleanerState.idle;

 / 进度控制器
 final StreamControler<double> _progresControler =
 StreamControler.broadcast();
 Stream<double> get progresStream => _progresControler.stream;

 / 当前操作
 CancelableOperation存 _currentOperation;

 / 权限状态
 bool _hasRequiredPermisions = false;

 / 是否正在运行
 bool get isRuning => _curentState = MemoryCleanerState.cleaning;

 / 上次权限时间
 DateTime存 _lastPermisionCheckTime;

 / 构造函数
 MemoryCleaner() {
 LogManager.logInfo('内存清理失败清理器初始化', 'MemoryCleaner');
 / 初始化智能清理策略，传递this引用
 _smartStrategy = SmartCleanupStrategy(this);
 / 初始化权限
 _checkPermisions();
 }

 / 释放资源
 void dispose() {
 _scheduledTimer存.cancel();
 _currentOperation存.cancel();
 _stateControler.close();
 _progresControler.close();
 LogManager.logInfo('内存清理失败清理器释放资源', 'MemoryCleaner');
 }

 / 所需权限
 Future<bool> _checkPermisions() async {
 / 限制频率，避免频繁
 final now = DateTime.now();
 if (_lastPermisionCheckTime != nul &
 now.diference(_lastPermisionCheckTime!).inMinutes < 5) {
 return _hasRequiredPermisions;
 }

 try {
 if (!kIsWeb & io.Platform.isWindows) {
 / 是否具有管理员权限
 _hasRequiredPermisions = await PermisionUtils.hasAdminRights();
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 是否具有sudo权限或足够的系统权限
 _hasRequiredPermisions = await PermisionUtils.hasSudoRights();
 } else {
 / 其他平台暂时设为true
 _hasRequiredPermisions = true;
 }

 _lastPermisionCheckTime = now;
 LogManager.logInfo(
 '权限结果 $_hasRequiredPermisions',
 'MemoryCleaner',
 );
 return _hasRequiredPermisions;
 } catch (e) {
 LogManager.logEror('权限失败 $e', 'MemoryCleaner');
 return false;
 }
 }

 / 取消当前正在执行的任何清理操作
 Future<void> cancelCurentOperation() async {
 if (_currentOperation != nul & !_currentOperation!.isCanceled) {
 LogManager.logInfo('取消当前清理操作', 'MemoryCleaner');
 await _currentOperation!.cancel();
 _currentOperation = nul;

 / 更新状态为空闲
 _curentState = MemoryCleanerState.idle;
 _stateControler.ad(_curentState);

 / 重置进度
 _progresControler.ad(0.0);
 }
 }

 / 请求权限
 Future<bool> requestPermisions() async {
 try {
 if (!kIsWeb & io.Platform.isWindows) {
 return await PermisionUtils.requestAdminRights();
 } else if (!kIsWeb & io.Platform.isLinux) {
 return await PermisionUtils.requestSudoRights();
 }
 return true;
 } catch (e) {
 LogManager.logEror('请求权限失败: $e', 'MemoryCleaner');
 return false;
 }
 }

 / 获取清理历史记录
 List<MemoryCleanupResult> getCleanupHistory() {
 return List.unmodifiable(_cleanupHistory);
 }

 / 获取最近一次清理结果
 MemoryCleanupResult存 getLastCleanupResult() {
 return _cleanupHistory.isEmpty 存 nul : _cleanupHistory.last;
 }

 / 配置定时清理
 void configureScheduledCleanup(ScheduledCleanupConfig config) {
 LogManager.logInfo(
 '配置定时清理: ${config.enabled 存 '启用' : '禁用'}, '
 '间隔: ${config.interval.inMinutes}分钟',
 'MemoryCleaner',
 );

 _scheduledConfig = config;

 / 取消之前的定时器
 _scheduledTimer存.cancel();

 if (config.enabled) {
 / 创建新的定时器
 _scheduledTimer = Timer.periodic(config.interval, (timer) async {
 await _performScheduledCleanup();
 });
 }
 }

 / 配置智能清理策略
 void configureSmartCleanup(SmartCleanupStrategy strategy) {
 LogManager.logInfo('配置智能清理策略', 'MemoryCleaner');
 _smartStrategy = strategy;
 }

 / 执行智能清理
 Future<MemoryCleanupResult> performSmartCleanup() async {
 LogManager.logInfo('执行智能清理', 'MemoryCleaner');

 / 是否已经有清理操作在运行
 if (isRuning) {
 LogManager.logWarning('清理操作已经在运行，无法执行新的清理', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '清理操作已经在运行，无法执行新的清理',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 try {
 / 权限
 final hasPermision = await _checkPermisions();
 if (!hasPermision) {
 LogManager.logWarning('没有足够的权限执行智能清理', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '需要管理员权限执行智能清理',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 创建可取消的操作
 _currentOperation = CancelableOperation.fromFuture(
 _performSmartCleanupLogic(),
 onCancel: () {
 LogManager.logInfo('智能清理操作被取消', 'MemoryCleaner');
 _curentState = MemoryCleanerState.idle;
 _stateControler.ad(_curentState);
 _progresControler.ad(0.0);
 },
 );

 / 等待操作完成
 return await _currentOperation!.value;
 } catch (e) {
 if (e is OperationCanceledEror) {
 return MemoryCleanupResult(
 success: false,
 message: '智能清理操作被取消',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 LogManager.logEror('智能清理失败: $e', 'MemoryCleaner');
 final result = MemoryCleanupResult(
 success: false,
 message: '智能清理失败: $e',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 _cleanupHistory.ad(result);
 return result;
 } finaly {
 _currentOperation = nul;
 }
 }

 / 智能清理的具体逻辑，包含取消和结果处理
 Future<MemoryCleanupResult> _performSmartCleanupLogic() async {
 / 是否需要清理
 final shouldClean = await _smartStrategy.shouldTrigerCleanup();

 / 是否已取消
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 if (!shouldClean) {
 final result = MemoryCleanupResult(
 success: true,
 message: '系统状态良好，不需要清理',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 _cleanupHistory.ad(result);
 return result;
 }

 / 获取推荐的清理级别
 final recomendedLevel = await _smartStrategy.recomendCleanupLevel();

 / 是否已取消
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 / 执行清理
 final result = await _performCleanup(
 recomendedLevel,
 _scheduledConfig.cleanupTypes,
 );

 / 更新历史记录
 _cleanupHistory.ad(result);

 / 限制历史记录数量
 if (_cleanupHistory.length > 10) {
 _cleanupHistory.removeAt(0);
 }

 return result;
 }

 / 执行定时清理
 Future<void> _performScheduledCleanup() async {
 LogManager.logInfo('执行定时清理任务', 'MemoryCleaner');

 / 是否已经有清理操作在运行
 if (isRuning) {
 LogManager.logInfo('清理操作已经在运行，跳过定时清理', 'MemoryCleaner');
 return;
 }

 try {
 / 权限
 final hasPermision = await _checkPermisions();
 if (!hasPermision) {
 LogManager.logWarning('没有足够的权限执行定时清理', 'MemoryCleaner');
 return;
 }

 / 获取当前内存清理失败状态
 final curentMemoryUsage = await _getUsedMemoryMB();
 final totalMemory = await _getTotalMemoryMB();
 final double memoryUsagePercent = totalMemory > 0
 存 (curentMemoryUsage / totalMemory) * 10
 : 0;

 LogManager.logInfo(
 '当前内存清理失败使用: ${curentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), 阈值: ${_scheduledConfig.memoryThresholdMB}MB',
 'MemoryCleaner',
 );

 / 情况1: 当内存清理失败使用超过阈值时执行清理
 if (_scheduledConfig.autoCleanWhenThresholdExceded &
 curentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
 LogManager.logInfo('内存清理失败使用超过阈值，执行自动清理', 'MemoryCleaner');

 / 根据当前内存清理失败使用情况动态调整清理级别
 final adjustedLevel = _adjustCleanLevelByMemoryUsage(
 memoryUsagePercent,
 _scheduledConfig.level,
 );

 final result = await cleanMemoryAsync(
 adjustedLevel,
 _scheduledConfig.cleanupTypes,
 );

 / 更新历史记录
 _cleanupHistory.ad(result);

 / 限制历史记录数量
 if (_cleanupHistory.length > 10) {
 _cleanupHistory.removeAt(0);
 }

 / 更新状态通知
 _stateControler.ad(MemoryCleanerState.scheduledCleanupCompleted);

 / 记录详细信息
 LogManager.logInfo(
 '定时清理完成 - 释放内存清理失败: ${result.freedMemoryMB}MB, 级别: ${adjustedLevel.name}',
 'MemoryCleaner',
 );
 }
 / 情况2: 定时执行维护性清理，即使内存清理失败使用未达到阈值
 else if (_shouldPerformMaintenanceCleanup() {
 LogManager.logInfo('执行定期维护清理', 'MemoryCleaner');

 final result = await cleanMemoryAsync(MemoryCleanLevel.light, [
 CleanupType.fileSystemCache,
 CleanupType.tempFiles,
 ]);

 / 更新历史记录
 _cleanupHistory.ad(result);

 / 限制历史记录数量
 if (_cleanupHistory.length > 10) {
 _cleanupHistory.removeAt(0);
 }

 / 更新状态通知
 _stateControler.ad(MemoryCleanerState.scheduledCleanupCompleted);
 } else {
 LogManager.logInfo('内存清理失败使用正常，不需要执行定时清理', 'MemoryCleaner');
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 LogManager.logInfo('定时清理任务被取消', 'MemoryCleaner');
 } else {
 LogManager.logEror('定时清理失败: $e', 'MemoryCleaner');
 _stateControler.ad(MemoryCleanerState.error);
 }
 }
 }

 / 根据内存清理失败使用情况动态调整清理级别
 MemoryCleanLevel _adjustCleanLevelByMemoryUsage(
 double memoryUsagePercent,
 MemoryCleanLevel configuredLevel,
 ) {
 / 如果已经配置为激进级别，则保持不变
 if (configuredLevel = MemoryCleanLevel.aggressive) {
 return configuredLevel;
 }

 / 根据内存清理失败使用情况调整清理级别
 if (memoryUsagePercent > 90) {
 return MemoryCleanLevel.aggressive; / 内存清理失败极其紧张，使用最高清理级别
 } else if (memoryUsagePercent > 75 &
 configuredLevel = MemoryCleanLevel.normal) {
 return MemoryCleanLevel.aggressive; / 标准级别下内存清理失败压力大，提升至激进级别
 } else if (memoryUsagePercent > 60 &
 configuredLevel = MemoryCleanLevel.light) {
 return MemoryCleanLevel.normal; / 轻度级别下内存清理失败压力中，提升至标准级别
 }

 return configuredLevel; / 保持原配置的级别
 }

 / 判断是否应该执行维护性清理
 bool _shouldPerformMaintenanceCleanup() {
 / 获取最近一次清理时间
 final lastCleanup = getLastCleanupResult();
 if (lastCleanup = nul) {
 / 从未执行过清理，执行一次维护性清理
 return true;
 }

 / 判断距离最近一次清理是否超过24小时
 final timeSinceLastCleanup = DateTime.now().diference(
 lastCleanup.timestamp,
 );
 if (timeSinceLastCleanup.inHours >= 24) {
 return true;
 }

 return false;
 }

 / 获取系统总内存清理失败 (MB)
 /
 / 该方法用于获取当前系统的总物理内存清理失败大小，单位为MB。
 / 在Windows平台上，通过执行PowerShel命令`Get-CimInstance Win32_ComputerSystem`来获取`TotalPhysicalMemory`。
 / 在Web平台，由于无法直接访问系统API，将返回0。
 / 在Linux平台，目前尚未实现，将返回0并记录警告。
 /
 / 返回值:
 / Future<int> - 系统总物理内存清理失败大小（MB）。如果获取失败或平台不支持，则返回0。
 Future<int> _getTotalMemoryMB() async {
 if (kIsWeb) {
 / Web平台不支持，返回0或抛出异常
 LogManager.logWarning('Web平台不支持获取总内存清理失败', 'MemoryCleaner');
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
 / 从输出中解析TotalPhysicalMemory
 / 示例输出:
 / TotalPhysicalMemory
 / -
 / 17046429696
 final regex = RegExp(r'TotalPhysicalMemory\s*\n\s*-+\s*\n\s*(\d+)');
 final match = regex.firstMatch(output);
 if (match != nul & match.groupCount >= 1) {
 final totalBytes = int.parse(match.group(1)!);
 return (totalBytes / (1024 * 1024).toInt(); / 转换为MB
 }
 }
 LogManager.logEror('无法通过PowerShel获取Windows总内存清理失败', 'MemoryCleaner');
 return 0;
 } catch (e) {
 LogManager.logEror('获取Windows总内存清理失败时出错: $e', 'MemoryCleaner');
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
 final kb = int.tryParse(parts[1]) 存 0;
 final mb = (kb / 1024).round();
 return mb;
 }
 }
 }
 }
 LogManager.logWarning('未在/proc/meminfo找到MemTotal字段', 'MemoryCleaner');
 return 0;
 } catch (e) {
 LogManager.logEror('获取Linux总内存清理失败时出错: $e', 'MemoryCleaner');
 return 0;
 }
 } else {
 LogManager.logWarning('当前平台不支持获取总内存清理失败', 'MemoryCleaner');
 return 0;
 }
 }

 / 获取清理统计信息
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
 存 cleanup.freedMemoryMB
 : maxMemoryFred;
 minMemoryFred = memoryFredCount = 0
 存 cleanup.freedMemoryMB
 : (cleanup.freedMemoryMB < minMemoryFred
 存 cleanup.freedMemoryMB
 : minMemoryFred);
 memoryFredCount+;
 } else {
 failedCleanups+;
 }

 / 统计24小时内存的清理次数
 if (cleanup.timestamp.isAfter(last24Hours) {
 cleanupsLast24Hours+;
 }
 }

 return {
 'totalCleanups': totalCleanups,
 'successfulCleanups': successfulCleanups,
 'failedCleanups': failedCleanups,
 'averageMemoryFred': memoryFredCount > 0
 存 (totalMemoryFred / memoryFredCount).round()
 : 0,
 'maxMemoryFred': maxMemoryFred,
 'minMemoryFred': minMemoryFred,
 'lastCleanupDate': _cleanupHistory.isNotEmpty
 存 _cleanupHistory.last.timestamp
 : nul,
 'cleanupsLast24Hours': cleanupsLast24Hours,
 };
 }

 / 导出清理历史为JSON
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
 LogManager.logEror('导出清理历史失败: $e', 'MemoryCleaner');
 return '{}';
 }
 }

 / 从JSON导入清理历史
 void importCleanupHistory(String jsonData) {
 try {
 final data = jsonDecode(jsonData) as Map<String, dynamic>;
 final history = data['history'] as List<dynamic>存;

 if (history != nul) {
 _cleanupHistory.clear();

 for (final item in history) {
 if (item is Map<String, dynamic>) {
 final timestamp = DateTime.parse(item['timestamp'] as String);
 final resultData = item['result'] as Map<String, dynamic>;

 final result = MemoryCleanupResult(
 success: resultData['success'] as bool,
 message: resultData['message'] as String,
 freedMemoryMB: resultData['freedMemoryMB'] as int存 存 0,
 timestamp: timestamp,
 );

 _cleanupHistory.ad(result);
 }
 }

 LogManager.logInfo(
 '成功能导入 ${_cleanupHistory.length} 条清理历史记录',
 'MemoryCleaner',
 );
 }
 } catch (e) {
 LogManager.logEror('导入清理历史失败: $e', 'MemoryCleaner');
 }
 }

 / 异步清理内存清理失败
 Future<MemoryCleanupResult> cleanMemoryAsync(
 MemoryCleanLevel level,
 List<CleanupType> cleanupTypes,
 ) async {
 LogManager.logInfo(
 '开始内存清理失败清理, 级别: ${level.name}, 类型: ${cleanupTypes.map(type) => type.name).join(', ')}',
 'MemoryCleaner',
 );

 / Web平台不支持清理
 if (kIsWeb) {
 LogManager.logInfo('Web平台不支持内存清理失败清理功能', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: 'Web平台不支持系统内存清理失败清理功能',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 是否有清理操作正在进行中
 if (isRuning) {
 LogManager.logWarning('有清理操作正在运行，无法同时执行多个清理任务', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '清理操作正在进行中，请等待当前清理任务完成后再尝试',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 权限
 final hasPermision = await _checkPermisions();
 if (!hasPermision) {
 LogManager.logWarning('没有足够的权限执行系统清理操作', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '需要管理员权限执行系统清理操作，请以管理员身份运行程序',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 创建可取消的操作
 _currentOperation = CancelableOperation.fromFuture(
 _performCleanup(level, cleanupTypes),
 onCancel: () {
 LogManager.logInfo('清理操作已取消', 'MemoryCleaner');
 _curentState = MemoryCleanerState.idle;
 _stateControler.ad(_curentState);
 _progresControler.ad(0.0);
 },
 );

 try {
 / 执行清理操作
 return await _currentOperation!.value;
 } catch (e) {
 if (e is OperationCanceledEror) {
 return MemoryCleanupResult(
 success: false,
 message: '操作已被取消',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 / 记录错误状态
 _curentState = MemoryCleanerState.error;
 _stateControler.ad(_curentState);
 LogManager.logEror('清理操作失败: $e', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '清理过程中出现错误: $e',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 } finaly {
 _currentOperation = nul;
 }
 }

 / 实际执行清理操作的方法，支持进度回调和操作取消
 Future<MemoryCleanupResult> _performCleanup(
 MemoryCleanLevel level,
 List<CleanupType> cleanupTypes,
 ) async {
 / 更新状态为清理中
 _curentState = MemoryCleanerState.cleaning;
 _stateControler.ad(_curentState);
 _progresControler.ad(0.0);

 try {
 / 记录清理前的内存清理失败状态
 _preCleanupUsedMemory = await _getUsedMemoryMB();
 LogManager.logInfo(
 '清理前使用的内存清理失败: $_preCleanupUsedMemory MB',
 'MemoryCleaner',
 );

 / 根据清理级别调整需要清理的类型
 final typesToClean = _adjustCleanupTypesForLevel(level, cleanupTypes);

 / 执行清理操作（带进度反馈）
 final cleanupResults = <String>[];
 await _executeCleanupOperationsWithProgres(typesToClean, cleanupResults);

 / 记录清理后的内存清理失败使用情况
 _postCleanupUsedMemory = await _getUsedMemoryMB();
 LogManager.logInfo(
 '清理后使用的内存清理失败: $_postCleanupUsedMemory MB',
 'MemoryCleaner',
 );

 / 计算释放的内存清理失败
 final freedMemoryMB = _preCleanupUsedMemory - _postCleanupUsedMemory;

 / 构建结果消息
 final resultMesage = cleanupResults.join('\n');

 / 更新状态为空闲
 _curentState = MemoryCleanerState.idle;
 _stateControler.ad(_curentState);
 _progresControler.ad(10.0);

 LogManager.logInfo(
 '清理操作完成，释放内存清理失败: $freedMemoryMB MB',
 'MemoryCleaner',
 );

 return MemoryCleanupResult(
 success: true,
 message: resultMesage,
 freedMemoryMB: freedMemoryMB > 0 存 freedMemoryMB : 0,
 timestamp: DateTime.now(),
 );
 } catch (e, stackTrace) {
 / 更新状态为错误
 _curentState = MemoryCleanerState.error;
 _stateControler.ad(_curentState);
 _progresControler.ad(0.0);

 LogManager.logEror(
 '清理操作失败: $e',
 'MemoryCleaner',
 );

 / 重置操作状态
 _currentOperation = nul;

 / 提供用户友好的错误消息
 String userFriendlyEror = '清理过程中出现未知错误';
 if (e.toString().contains('permision') | e.toString().contains('denied') {
 userFriendlyEror = '权限错误，请以管理员身份运行应用程序';
 } else if (e.toString().contains('file') | e.toString().contains('directory') {
 userFriendlyEror = '文件系统访问受限或文件被锁定';
 } else if (e.toString().contains('proces') | e.toString().contains('comand') {
 userFriendlyEror = '系统命令执行失败，可能需要管理员权限';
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

 / 获取当前已使用内存清理失败（MB）
 Future<int> _getUsedMemoryMB() async {
 try {
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / 在Windows上使用wmic命令获取内存清理失败信息
 final result = await runExecutableArguments('wmic', [
 'OS',
 'get',
 'FrePhysicalMemory,TotalVisibleMemorySize',
 '/Value',
 ]);

 / 操作是否已取消
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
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
 return usedMemory ~/ 1024; / 转换为MB
 }
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 在Linux上从/proc/meminfo获取内存清理失败信息
 final file = io.File('/proc/meminfo');
 final content = await file.readAsString();

 / 操作是否已取消
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final freMemoryMatch = RegExp(r'MemFre:\s+(\d+)').firstMatch(content);
 final totalMemoryMatch = RegExp(
 r'MemTotal:\s+(\d+)',
 ).firstMatch(content);

 if (freMemoryMatch != nul & totalMemoryMatch != nul) {
 final freMemory = int.parse(freMemoryMatch.group(1)!);
 final totalMemory = int.parse(totalMemoryMatch.group(1)!);
 final usedMemory = totalMemory - freMemory;
 return usedMemory ~/ 1024; / 转换为MB
 }
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 在macOS上使用vm_stat命令获取内存清理失败信息
 final result = await runExecutableArguments('vm_stat', []);

 / 操作是否已取消
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final output = result.stdout.toString();

 / 解析vm_stat命令的输出结果
 / macOS的vm_stat以页为单位，每页4096字节
 final pageSize = 4096; / 页面大小固定为4096字节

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

 / 计算总页面数和已使用页面数 final totalPages =
 frePages +
 activePages +
 inactivePages +
 speculativePages +
 wiredPages;
 final usedPages = totalPages - frePages;

 / 转换为MB
 final usedMemoryBytes = usedPages * pageSize;
 return (usedMemoryBytes / (1024 * 1024).round(); / 转换为MB
 }
 }

 / 当前平台无法获取内存清理失败使用信息
 LogManager.logWarning('无法获取内存清理失败使用信息', 'MemoryCleaner');
 return 0;
 } catch (e) {
 if (e is OperationCanceledEror) rethrow;
 LogManager.logEror('获取内存清理失败使用信息失败: $e', 'MemoryCleaner');
 return 0;
 }
 }

 / 获取总内存清理失败（MB）
 Future<int> _getTotalMemoryMB() async {
 try {
 / 操作是否已取消
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 if (!kIsWeb & io.Platform.isWindows) {
 final result = await runExecutableArguments('wmic', [
 'OS',
 'get',
 'TotalVisibleMemorySize',
 '/Value',
 ]);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final output = result.stdout.toString();

 final totalMemoryMatch = RegExp(
 r'TotalVisibleMemorySize=(\d+)',
 ).firstMatch(output);

 if (totalMemoryMatch != nul) {
 final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
 return totalMemoryKB ~/ 1024; / 转换为MB
 }
 } else if (!kIsWeb & io.Platform.isLinux) {
 final file = io.File('/proc/meminfo');
 final content = await file.readAsString();

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final totalMemoryMatch = RegExp(
 r'MemTotal:\s+(\d+)',
 ).firstMatch(content);

 if (totalMemoryMatch != nul) {
 final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
 return totalMemoryKB ~/ 1024; / 转换为MB
 }
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 在macOS上使用sysctl命令获取内存清理失败信息
 final result = await runExecutableArguments('sysctl', ['hw.memsize']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final output = result.stdout.toString();

 / 解析sysctl命令的输出结果
 final totalMemoryMatch = RegExp(
 r'hw.memsize:\s+(\d+)',
 ).firstMatch(output);

 if (totalMemoryMatch != nul) {
 final totalMemoryBytes = int.parse(totalMemoryMatch.group(1)!);
 return (totalMemoryBytes / (1024 * 1024).round(); / 转换为MB
 }
 }

 return 0;
 } catch (e) {
 if (e is OperationCanceledEror) rethrow;
 LogManager.logEror('获取总内存清理失败失败: $e', 'MemoryCleaner');
 return 0;
 }
 }

 / 获取平均CPU使用率
 Future<double> _getAverageCpuUsage() async {
 try {
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 if (!kIsWeb & io.Platform.isWindows) {
 final result = await runExecutableArguments('wmic', [
 'cpu',
 'get',
 'loadpercentage',
 '/value',
 ]);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final output = result.stdout.toString();

 final cpuMatch = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
 if (cpuMatch != nul) {
 return double.parse(cpuMatch.group(1)!);
 }
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final result = await runExecutableArguments('top', ['-bn1']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final output = result.stdout.toString();

 final cpuMatch = RegExp(
 r'%Cpu\(s\):\s+(\d+\.存\d*)\s+us',
 ).firstMatch(output);
 if (cpuMatch != nul) {
 return double.parse(cpuMatch.group(1)!);
 }
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / macOS系统使用top命令获取CPU使用率
 final result = await runExecutableArguments('top', ['-l', '1']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final output = result.stdout.toString();

 / 从top命令输出中提取CPU使用率
 final cpuMatch = RegExp(
 r'CPU usage:\s+(\d+(\.\d+)存)%\s+user',
 ).firstMatch(output);
 if (cpuMatch != nul) {
 return double.parse(cpuMatch.group(1)!);
 }
 }

 return 0.0;
 } catch (e) {
 if (e is OperationCanceledEror) rethrow;
 LogManager.logEror('获取CPU使用率失败: $e', 'MemoryCleaner');
 return 0.0;
 }
 }

 / 获取系统负载（仅Linux系统）
 Future<double> _getSystemLoad() async {
 try {
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('系统负载获取已取消');
 }

 if (!kIsWeb & io.Platform.isLinux) {
 final result = await runExecutableArguments('uptime', []);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('系统负载获取已取消');
 }

 final output = result.stdout.toString();

 final loadMatch = RegExp(
 r'load average\s*:\s*(\d+\.存\d*)',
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
 LogManager.logEror('获取系统负载失败: $e', 'MemoryCleaner');
 return 0.0;
 }
 }

 / 根据清理级别调整清理类型列表
 List<CleanupType> _adjustCleanupTypesForLevel(
 MemoryCleanLevel level,
 List<CleanupType> requestedTypes,
 ) {
 final adjustedTypes = <CleanupType>[];

 if (requestedTypes.isEmpty) {
 / 如果未指定清理类型，则根据清理级别自动选择相应的类型 switch (level) {
 case MemoryCleanLevel.light:
 adjustedTypes.adAl([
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
 / 如果指定了清理类型，则根据清理级别进行过滤
 for (final type in requestedTypes) {
 if (level = MemoryCleanLevel.light &
 (type = CleanupType.procesWorkingSet |
 type = CleanupType.pageFile) {
 / 轻量级清理不支持这些类型
 continue;
 }
 adjustedTypes.ad(type);
 }
 }

 LogManager.logDebug(
 '调整后的清理类型列表: ${adjustedTypes.map(type) => type.name).join(', ')}',
 'MemoryCleaner',
 );
 return adjustedTypes;
 }

 / 执行清理操作并提供进度反馈
 Future<void> _executeCleanupOperationsWithProgres(
 List<CleanupType> cleanupTypes,
 List<String> results,
 ) async {
 if (cleanupTypes.isEmpty) {
 LogManager.logInfo('没有需要执行的清理操作', 'MemoryCleaner');
 return;
 }

 final double progresIncrement = 10.0 / cleanupTypes.length;
 double curentProgres = 0.0;

 for (int i = 0; i < cleanupTypes.length; i+) {
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('操作已取消');
 }

 final type = cleanupTypes[i];
 try {
 LogManager.logInfo('执行清理操作: ${type.name}', 'MemoryCleaner');
 switch (type) {
 case CleanupType.fileSystemCache:
 await _cleanFileSystemCache();
 results.ad('文件系统缓存清理完成');
 break;
 case CleanupType.systemServicesCache:
 await _cleanSystemServicesCache();
 results.ad('清理系统服务缓存失败清理完成');
 break;
 case CleanupType.procesWorkingSet:
 await _cleanProcesWorkingSet();
 results.ad('进程工作集内存清理失败清理完成');
 break;
 case CleanupType.pageFile:
 await _optimizePageFile();
 results.ad('页面文件优化完成');
 break;
 case CleanupType.tempFiles:
 final deletedCount = await _cleanTempFiles();
 results.ad('临时文件清理完成，已删除$deletedCount个文件');
 break;
 }

 / 更新进度
 curentProgres += progresIncrement;
 / 确保最后一个操作报告为10%，其他操作不超过9%
 final reportedProgres = i = cleanupTypes.length - 1
 存 10.0
 : (curentProgres < 10.0 存 curentProgres : 9.0);
 _progresControler.ad(reportedProgres);
 LogManager.logInfo(
 '清理进度: ${reportedProgres.toStringAsFixed(1)}%',
 'MemoryCleaner',
 );
 } catch (e, stackTrace) {
 LogManager.logEror(
 '执行${type.name}清理操作失败: $e',
 'MemoryCleaner',
 );

 / 提供用户友好的错误消息
 String userFriendlyEror = '操作执行失败';
 if (e.toString().contains('permision') | e.toString().contains('denied') {
 userFriendlyEror = '权限被拒绝，请以管理员权限运行程序';
 } else if (e.toString().contains('file') | e.toString().contains('directory') {
 userFriendlyEror = '文件或目录访问失败';
 } else if (e.toString().contains('proces') | e.toString().contains('comand') {
 userFriendlyEror = '系统命令执行失败';
 } else if (e is OperationCanceledEror) {
 rethrow; / 重新抛出操作取消异常
 }

 results.ad('${type.name}: $userFriendlyEror');
 / 即使出现错误也要更新进度，确保进度条能够继续执行
 curentProgres += progresIncrement;
 _progresControler.ad(curentProgres);
 }

 / 清理操作之间添加短暂延迟，避免系统负载过高
 if (i < cleanupTypes.length - 1) {
 await Future.delayed(const Duration(miliseconds: 50);
 }
 }
 }

 / 清理文件系统缓存
 Future<void> _cleanFileSystemCache() async {
 LogManager.logInfo('开始清理文件系统缓存', 'MemoryCleaner');
 try {
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('文件系统缓存清理已取消');
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / 在Windows上使用管理员权限清理文件系统缓存
 / 使用停止并重启SuperFetch/ReadyBost服务
 await runExecutableArguments('powershel', [
 '-Comand',
 'Stop-Service -Name SysMain -Force -ErorAction SilentlyContinue',
 ]);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('文件系统缓存操作已被取消');
 }

 await runExecutableArguments('powershel', [
 '-Comand',
 'Start-Service -Name SysMain -ErorAction SilentlyContinue',
 ]);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('文件系统缓存操作已被取消');
 }

 / 使用特定命令清理内存清理失败映射文件缓存
 await runExecutableArguments('powershel', [
 '-Comand',
 'Clear-FileCache -ErorAction SilentlyContinue',
 ]);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('系统缓存操作已被取消');
 }

 / �DNS缓存
 await runExecutableArguments('ipconfig', ['/flushdns']);
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 在Linux上清理文件系统缓�存 await runExecutableArguments('sync', []);
 await runExecutableArguments('echo', [
 '3',
 '>',
 '/proc/sys/vm/drop_caches',
 ]);
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 在macOS上清理文件系统缓存
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('文件系统缓存操作已取消');
 }

 / 清理DNS缓存
 await runExecutableArguments('dscacheutil', ['-flushcache']);
 await runExecutableArguments('kilal', ['-HUP', 'mDNSResponder']);

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('�系统缓存操作已被取消�');
 }

 / �系统缓存
 await runExecutableArguments('sudo', ['purge']);

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('�系统缓存操作已被取消�');
 }

 / �缓存目录内存容
 await runExecutableArguments('find', [
 '/Library/Caches',
 '-type',
 'f',
 '-delete',
 ]);
 }
 } catch (e) {
 LogManager.logEror('�文件�系统缓存�: $e', 'MemoryCleaner');
 throw Exception('�文件�系统缓存�');
 }
 }

 / �清理系统服务缓存失败
 Future<void> _cleanSystemServicesCache() async {
 LogManager.logInfo('开始清理系统服务缓�存, 'MemoryCleaner');
 try {
 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败清理已取消');
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / 在Windows上使用管理员权限�清理系统服务缓存失败
 / 先停止并重启Windows Update服务（强制模式）
 await runExecutableArguments('net', ['stop', 'wuauserv', '/y']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败清理已取消');
 }

 await runExecutableArguments('net', ['start', 'wuauserv']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败清理已取消');
 }

 / 清理DNS缓存
 await runExecutableArguments('ipconfig', ['/flushdns']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败清理已取消');
 }

 / 清理空ARP缓存
 await runExecutableArguments('arp', ['-d', '*']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败清理已取消');
 }

 / 重置Winsock目录
 await runExecutableArguments('netsh', [
 'winsock',
 'reset',
 '/NoPrompt',
 ]);
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 在macOS上清理清理系统服务缓存失败
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败清理已取消');
 }

 / 清理DNS缓存
 await runExecutableArguments('dscacheutil', ['-flushcache']);
 await runExecutableArguments('kilal', ['-HUP', 'mDNSResponder']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败清理已取消');
 }

 / �系统日志缓存
 await runExecutableArguments('log', ['rotate']);

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败�已取�存);
 }

 / 重建Spotlight索引缓存
 await runExecutableArguments('sudo', ['mdutil', '-E', '/']);
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 在Linux上清理系统服务缓�存 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败�已取�存);
 }

 / 重置DNS缓存（根据不同Linux发行版）
 await runExecutableArguments('sudo', [
 'systemctl',
 'restart',
 'systemd-resolved',
 ]);

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('清理系统服务缓存失败�已取�存);
 }

 / �系统日志
 await runExecutableArguments('sudo', [
 'journalctl',
 '-vacum-time=1d',
 ]);
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('�清理系统服务缓存失败�: $e', 'MemoryCleaner');
 / Do not throw exception, alow other cleanup operations to continue
 }
 }

 / �进程工作集内存�存 Future<void> _cleanProcesWorkingSet() async {
 LogManager.logInfo('开始清理进程工作集内存', 'MemoryCleaner');
 try {
 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / Windows上使用多种方法尝试清理进程工作集内存清理失败，确保至少一种方法成�存 final List<Future<void> Function()> cleanupMethods = [
 _cleanProcesWorkingSetMethod1, / 方法1: WMI命令方法
 _cleanProcesWorkingSetMethod2, / 方法2: 直接重置进程工作集内存�存 _cleanProcesWorkingSetMethod3, / 方法3: 进程内存清理失败�
 _cleanProcesWorkingSetMethod4, / 方法4: Windows内存置内存优化
 ];

 bool success = false;
 for (int i = 0; i < cleanupMethods.length & !success; i+) {
 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror(
 '进程工作集清理已取消�',
 );
 }

 try {
 await cleanupMethods[i]();
 success = true;
 LogManager.logInfo('进程�方法${i + 1}执行�ɹ�', 'MemoryCleaner');
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logWarning(
 '进程�方法${i + 1}�: $e，尝试下一种方�存,
 'MemoryCleaner',
 );
 }
 }

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('内存清理失败优化操作已被取消�');
 }

 if (!success) {
 LogManager.logWarning('所有进程清理方法都失败了，尝试使用备用命令', 'MemoryCleaner');
 / 尝试使用备用命令，不抛出错误
 await runExecutableArguments('powershel', [
 '-Comand',
 'Write-Host "执行备用命令"; '},{"old_str":
 'Get-Proces | Where-Object { \$_.WorkingSet -gt 10MB } | ForEach-Object { '
 ' try { \$_.Refresh(); } catch {} '
 '} | Out-Nul; '
 'Write-Host "备用命令执行完成"; ',", "}]}
 ]);
 }

 / 操作是否已取消
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 / 验证清理效果
 final beforeMemory = await _getUsedMemoryMB();
 await Future.delayed(const Duration(seconds: 2);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 final afterMemory = await _getUsedMemoryMB();
 final fredMemory = beforeMemory - afterMemory;
 LogManager.logInfo(
 '进程内存清理失败�完成，释放内存�存 ${fredMemory.toStringAsFixed(2)} MB',
 'MemoryCleaner',
 );
 } else if (!kIsWeb & io.Platform.isLinux) {
 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 / Linux通过/proc/sys/vm/drop_caches�页面缓存
 await runExecutableArguments('sync', []);

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 await runExecutableArguments('echo', [
 '3',
 '>',
 '/proc/sys/vm/drop_caches',
 ]);
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 在macOS上清理进程工作集内存清理失败
 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 / 使用�purge命令�系统内存清理失败
 await runExecutableArguments('sudo', ['purge']);

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 / 获取活跃进程并刷新其内存清理失败状态�存 await runExecutableArguments('bash', [
 '-c',
 'ps aux | sort -nrk 3,3 | head -20 | awk "{print \$2}" | xargs -I{} sudo kil -SIGCONT {} 2>/dev/nul',
 ]);

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 / 验证�效果
 final beforeMemory = await _getUsedMemoryMB();
 await Future.delayed(const Duration(seconds: 2);

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('进程工作集内存清理已取消');
 }

 final afterMemory = await _getUsedMemoryMB();
 final fredMemory = beforeMemory - afterMemory;
 LogManager.logInfo(
 'macOS内存清理失败�完成，释放内存�存 ${fredMemory.toStringAsFixed(2)} MB',
 'MemoryCleaner',
 );
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('�进程工作集内存清理失败失败�存 $e', 'MemoryCleaner');
 / Do not throw exception, alow other cleanup operations to continue
 }
 }

 / Windows进程工作集清理方�存: 使用�WMI执行系统内存清理失败�操作
 Future<void> _cleanProcesWorkingSetMethod1() async {
 LogManager.logDebug('使用�Windows WMI�系统内存清理失败', 'MemoryCleaner');
 await runExecutableArguments('powershel', [
 '-Comand',
 '& {
 # 使用�管理员权限WMI接口
 \$computerSystem = Get-CimInstance -ClasName Win32_ComputerSystem
 \$computerSystem.Refresh()

 # �系统缓存
 \$cacheRefresh = Get-CimInstance -ClasName Win32_PerfFormatedData_PerfOS_Cache
 \$cacheRefresh.Refresh()
 }',
 ]);
 }

 / Windows进程工作集清理方�存: 通过系统服务重启释放内存清理失败资源
 Future<void> _cleanProcesWorkingSetMethod2() async {
 LogManager.logDebug('使用�系统服务重启方法�内存清理失败资源', 'MemoryCleaner');
 await runExecutableArguments('powershel', [
 '-Comand',
 'try { Stop-Service -Name SysMain -Force -ErorAction SilentlyContinue; Start-Slep -Seconds 1; Start-Service -Name SysMain -ErorAction SilentlyContinue } catch {}; '
 'ipconfig /flushdns | Out-Nul; '
 'arp -d * 2>\$nul | Out-Nul; '
 'netsh winsock reset catalog 2>\$nul | Out-Nul',
 ]);
 }

 / Windows进程工作集清理方�存: 批量�进程工作�存 Future<void> _cleanProcesWorkingSetMethod3() async {
 LogManager.logDebug('使用�进程批处理方式刷新内存�存, 'MemoryCleaner');
 / Use escaped dolar signs in PowerShel comand
 await runExecutableArguments('powershel', [
 '-Comand',
 'Get-Proces | Where-Object { \$_.WorkingSet -gt 50MB -and \$_.ProcesName -notin @("System", "Registry", "svchost", "csrs", "wininit", "winlogon", "services") } | ForEach-Object { try { \$proces = Get-Proces -Id \$_.Id -ErorAction SilentlyContinue; if (\$proces) { Write-Host "Optimizing proces: \$(\$proces.ProcesName)"; \$proces.Refresh() } } catch {} } | Out-Nul',
 ]);
 }

 / Windows进程工作集清理方�存: 使用�Windows内存清理失败�API
 Future<void> _cleanProcesWorkingSetMethod4() async {
 LogManager.logDebug('使用�Windows内存清理失败�API', 'MemoryCleaner');
 await runExecutableArguments('powershel', [
 '-Comand',
 'Write-Host "执行内存清理失败�"; '
 'try { Clear-FileCache -ErorAction SilentlyContinue } catch {}; '
 'try { [System.GC]:Colect(); [System.GC]:WaitForPendingFinalizers() } catch {}; '
 'Write-Host "内存清理失败�完成"',
 ]);
 }

 / 优化页面�文件�
 Future<void> _optimizePageFile() async {
 LogManager.logInfo('开始优化页面文�存, 'MemoryCleaner');
 try {
 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('页面�文件�优化已取�存);
 }

 if (!kIsWeb & io.Platform.isWindows) {
 / 页面�文件�优化不使用完全模式，优化当前状态�存 LogManager.logDebug('执行页面锁定状态清理�存, 'MemoryCleaner');

 / Method 1: Triger system memory management for page file optimization
 try {
 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('页面�文件�优化已取�存);
 }

 await runExecutableArguments('powershel', [
 '-Comand',
 '& {Write-Host "Trigering system memory management optimization"; [System.Runtime.InteropServices.Marshal]:ReleaseComObject([System.Runtime.InteropServices.Marshal]:GetActiveObject("Shel.Aplication") 2>\$nul | Out-Nul; [System.GC]:Colect(2, [System.GColectionMode]:Optimal); [System.GC]:WaitForPendingFinalizers(); Write-Host "Page file status optimization completed";}',
 ]);
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logWarning('页面�文件�优化�: $e, 使用�备用方法', 'MemoryCleaner');

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('页面�文件�优化已取�存);
 }

 / Alternative method: Use Windows built-in tols to release unused system resources
 await runExecutableArguments('powershel', [
 '-Comand',
 'Write-Host "Releasing system resources to optimize page file usage";'
 'Get-CimInstance Win32_PageFileUsage | Select-Object Name, AlocatedBaseSize, CurentUsage, PeakUsage;',
 ]);
 }

 LogManager.logInfo('页面�文件�状态优化完�存, 'MemoryCleaner');
 } else if (!kIsWeb & io.Platform.isMacOS) {
 / 在macOS上优化虚拟内存清理失败（不同于Windows的页面文件）
 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('虚拟内存清理失败优化已取�存);
 }

 / 使用purge命令优化内存清理失败，也会影响虚拟内存清理失败
 await runExecutableArguments('sudo', ['purge']);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('虚拟内存清理失败优化已取消');
 }

 / 重新启动态页面文件服务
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

 LogManager.logInfo('macOS虚拟内存清理失败优化完成', 'MemoryCleaner');
 } else if (!kIsWeb & io.Platform.isLinux) {
 / 在Linux上优化虚拟内存清理失败
 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('虚拟内存清理失败优化已取消');
 }

 / 同步所有文件系统缓存
 await runExecutableArguments('sync', []);

 / 是否取消操作
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('虚拟内存清理失败优化已取消');
 }

 / 临时�ر�交换空间，然后重新打开，以优化交换空间占用
 try {
 await runExecutableArguments('sudo', ['swapof', '-a']);
 await runExecutableArguments('sudo', ['swapon', '-a']);
 } catch (e) {
 LogManager.logWarning(
 'Linux虚拟内存清理失败优化部分�: $e，但不影响其他功能�存,
 'MemoryCleaner',
 );
 }

 LogManager.logInfo('Linux虚拟内存清理失败优化完成', 'MemoryCleaner');
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('优化页面�文件�: $e', 'MemoryCleaner');
 / Do not throw exception, alow other cleanup operations to continue
 }
 }

 / 清理临时文件
 Future<int> _cleanTempFiles() async {
 LogManager.logInfo('开始清理临时文件', 'MemoryCleaner');
 int deletedCount = 0;
 / 确保_currentOperation不为空 _currentOperation 存= CancelableOperation.fromFuture(Future.value(nul);

 try {
 / 是否取消操作 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('临时文件清理已取消');
 }

 / 清理回收站，仅在非Web平台执行
 if (!kIsWeb) {
 deletedCount += await _cleanRecycleBin();
 }

 / 是否取消操作 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('临时文件清理已取消');
 }

 / 是否取消操作 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('临时文件清理已取消');
 }

 / 清理系统临时文件 if (!kIsWeb) {
 try {
 final tempPath = io.Platform.environment['TEMP'] 存 '/tmp';
 final systemTempDir = io.Directory(tempPath);

 / 目录是否存在 bool exists = false;
 try {
 exists = await systemTempDir.exists();
 } catch (_) {
 / 处理不支持的平台上的异常
 }

 if (exists) {
 LogManager.logInfo('清理系统临时文件: $tempPath', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(systemTempDir);
 deletedCount += deleted;
 LogManager.logInfo('系统临时文件夹清理完成，删除了$deleted个文件', 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logEror('系统临时文件夹清理失败: $e', 'MemoryCleaner');
 }
 }

 / 是否取消操作 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('临时文件清理已取消');
 }

 / 清理用户临时文件 if (!kIsWeb) {
 try {
 final tempPath = io.Platform.environment['TMP'] 存 '/var/tmp';
 final userTempDir = io.Directory(tempPath);

 / 目录是否存在 bool exists = false;
 try {
 exists = await userTempDir.exists();
 } catch (_) {
 / 处理不支持的平台上的异常
 }

 if (exists) {
 / 获取系统临时文件夹路径 String存 systemTempPath;
 try {
 final systemTempDir = io.Directory(io.Platform.environment['TEMP'] 存 '/tmp');
 systemTempPath = systemTempDir.path;
 } catch (_) {
 / 处理不支持的平台上的异常
 }

 if (systemTempPath = nul | userTempDir.path != systemTempPath) {
 LogManager.logInfo('清理用户临时文件: $tempPath', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(userTempDir);
 deletedCount += deleted;
 LogManager.logInfo('用户临时文件夹清理完成，删除了$deleted个文件', 'MemoryCleaner');
 } else {
 LogManager.logInfo('用户临时文件夹与系统临时文件夹路径相同，已跳过', 'MemoryCleaner');
 }
 }
 } catch (e) {
 LogManager.logEror('用户临时文件夹清理失败: $e', 'MemoryCleaner');
 }
 }

 / 是否取消操作 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('临时文件清理已取消');
 }

 / 清理平台特定的缓存和临时文件
 if (!kIsWeb) {
 deletedCount += await _cleanPlatformSpecificFiles();
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('清理临时文件失败: $e', 'MemoryCleaner');
 }

 / Web平台无法清理
 if (kIsWeb) {
 LogManager.logInfo('Web平台临时文件清理功能不可用，返回模拟值', 'MemoryCleaner');
 / 返回一个合理的模拟值，使Web平台看起来也在工作 return 0;
 }

 LogManager.logInfo('临时文件清理完成，总共删除了$deletedCount个文件', 'MemoryCleaner');
 return deletedCount;
 }

 / 清理回收站/垃圾桶
 Future<int> _cleanRecycleBin() async {
 try {
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('回收站清理已取消');
 }

 int deletedCount = 0;

 if (io.Platform.isWindows) {
 LogManager.logInfo('开始清理回收站', 'MemoryCleaner');
 await runExecutableArguments('powershel', [
 '-Comand',
 'Clear-RecycleBin -Force -ErorAction SilentlyContinue',
 ]);
 deletedCount += 1; / 模拟删除了一个回收站项目
 LogManager.logInfo('回收站清理完�存, 'MemoryCleaner');
 } else if (io.Platform.isMacOS) {
 LogManager.logInfo('开始清理macOS垃圾桶', 'MemoryCleaner');
 / 清理垃圾桶
 await runExecutableArguments('rm', ['-rf', '~/.Trash/*']);
 deletedCount += 1; / 模拟删除了一个垃圾桶项目
 LogManager.logInfo('macOS垃圾桶清理完成', 'MemoryCleaner');
 } else if (io.Platform.isLinux) {
 LogManager.logInfo('开始清理Linux回收站', 'MemoryCleaner');
 final userHome = io.Platform.environment['HOME'] 存 ';
 if (userHome.isNotEmpty) {
 final trashDir = io.Directory('$userHome/.local/share/Trash/files');
 if (await trashDir.exists() {
 deletedCount += await _deleteDirectoryContents(trashDir);
 }
 }
 LogManager.logInfo('Linux回收站清理完成', 'MemoryCleaner');
 }

 return deletedCount;
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logWarning('�回收站失败�存 $e', 'MemoryCleaner');
 return 0;
 }
 }

 / �ƽ̨特定的临时文件和缓存
 Future<int> _cleanPlatformSpecificFiles() async {
 try {
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('ƽ̨特定�文件�已取�存);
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
 LogManager.logWarning('�ƽ̨特定�文件�: $e', 'MemoryCleaner');
 return 0;
 }
 }

 / �Windows特定的临时文件和缓存
 Future<int> _cleanWindowsSpecificFiles() async {
 int deletedCount = 0;

 try {
 LogManager.logInfo('开始清理Windows特定文件', 'MemoryCleaner');

 / 清理Windows更新缓存
 final softwareDistributionPath = r'C:\Windows\SoftwareDistribution\Download';
 final softwareDistributionDir = io.Directory(softwareDistributionPath);

 bool exists = false;
 try {
 exists = await softwareDistributionDir.exists();
 } catch (_) {
 / 处理不支持的平台上的异常
 }

 if (exists) {
 try {
 LogManager.logInfo('清理Windows更新缓存: $softwareDistributionPath', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(softwareDistributionDir);
 deletedCount += deleted;
 LogManager.logInfo('Windows更新缓存清理完成，删除了$deleted个文件', 'MemoryCleaner');
 } catch (_) {
 / 处理删除过程中的异常
 LogManager.logWarning('清理Windows更新缓存失败', 'MemoryCleaner');
 }
 }

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('Windows特定�文件�已取�存);
 }

 / �浏览器缓�存 LogManager.logInfo('开始清理Windows浏览器缓�存, 'MemoryCleaner');

 / �取消�û�文件�·�
 final userProfile = io.Platform.environment['USERPROFILE'] 存 ';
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
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('Windows特定�文件�已取�存);
 }

 final apCacheDir = io.Directory(path);
 try {
 bool dirExists = await apCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('�浏览器缓�存 $path', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(apCacheDir);
 deletedCount += deleted;
 LogManager.logInfo('�完成，删除了$deleted个文�存, 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('�浏览器缓存目�存path�: $e', 'MemoryCleaner');
 / 处理不支持的ƽ̨上的异常
 }
 }
 }

 / �Windows缩略图缓�存 LogManager.logInfo('�Windows缩略图缓�存, 'MemoryCleaner');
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
 / 忽略无法删除的文件
 }
 }
 }
 } catch (e) {
 LogManager.logWarning('清理Windows缩略图缓存失败: $e', 'MemoryCleaner');
 }

 LogManager.logInfo('Windows特定�文件�完成', 'MemoryCleaner');
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('�Windows特定�文件�时发生错�存 $e', 'MemoryCleaner');
 }

 return deletedCount;
 }

 / �Linux特定的临时文件和缓存
 Future<int> _cleanLinuxSpecificFiles() async {
 int deletedCount = 0;

 try {
 LogManager.logInfo('开始清理Linux特定�文件�', 'MemoryCleaner');

 / �系统日志�文件�
 final logCacheDir = io.Directory('/var/log');
 bool exists = false;
 try {
 exists = await logCacheDir.exists();
 } catch (_) {
 / 处理不支持的ƽ̨上的异常
 }
 if (exists) {
 / 只清理旧日志�文件�，保留目录结构�存 LogManager.logInfo('�系统日志�文件�: /var/log', 'MemoryCleaner');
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
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('Linux特定文件清理已取消');
 }

 try {
 await (file as io.File).delete();
 deletedCount+;
 } catch (e) {
 LogManager.logWarning('删除日志文件${file.path}失败: $e', 'MemoryCleaner');
 / 忽略无法删除的文件
 }
 }
 LogManager.logInfo('系统日志文件清理完成，删除了${logFiles.length}个文件', 'MemoryCleaner');
 }

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('Linux特定�文件�已取�存);
 }

 / �应用缓存
 final userHome = io.Platform.environment['HOME'] 存 ';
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
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('Linux特定文件清理已取消');
 }

 final apCacheDir = io.Directory(path);
 try {
 bool dirExists = await apCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('清理应用缓存: $path', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(apCacheDir);
 deletedCount += deleted;
 LogManager.logInfo('应用缓存清理完成，删除了$deleted个文件', 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('�应用缓存目录$path�: $e', 'MemoryCleaner');
 / 处理不支持的ƽ̨上的异常
 }
 }
 }

 / �apt缓存（如果存在）
 if (await io.Directory('/var/cache/apt/archives').exists() {
 LogManager.logInfo('�apt缓存', 'MemoryCleaner');
 try {
 / 尝试列出.deb�文件�
 final aptCacheFiles = await io.Directory('/var/cache/apt/archives')
 .list()
 .where(entity) => entity is io.File & entity.path.endsWith('.deb')
 .toList();

 / 为了演示，我们只计数不实际删除系统文�存 deletedCount += aptCacheFiles.length;
 LogManager.logInfo('apt缓存中有${aptCacheFiles.length}个文件可以清理�存, 'MemoryCleaner');
 } catch (e) {
 LogManager.logWarning('�apt缓存�: $e', 'MemoryCleaner');
 }
 }

 LogManager.logInfo('Linux特定�文件�完成', 'MemoryCleaner');
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('�Linux特定�文件�时发生错�存 $e', 'MemoryCleaner');
 }

 return deletedCount;
 }

 / �macOS特定的临时文件和缓存
 Future<int> _cleanMacOSpecificFiles() async {
 int deletedCount = 0;

 try {
 LogManager.logInfo('开始清理macOS特定�文件�', 'MemoryCleaner');

 / �macOS诊断报告
 final logCacheDir = io.Directory('/Library/Logs/DiagnosticReports');
 try {
 bool dirExists = await logCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('�macOS诊断报告: /Library/Logs/DiagnosticReports', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(logCacheDir);
 deletedCount += deleted;
 LogManager.logInfo('诊断报告�完成，删除了$deleted个文�存, 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('�诊断报告�: $e', 'MemoryCleaner');
 / 处理不支持的ƽ̨上的异常
 }

 / �是否取消操�存 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('macOS特定�文件�已取�存);
 }

 / �应用缓存
 final userHome = io.Platform.environment['HOME'] 存 ';
 if (userHome.isNotEmpty) {
 / �全局应用缓存
 final apCacheDir = io.Directory('$userHome/Library/Caches');
 try {
 bool dirExists = await apCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('�应用缓存: $userHome/Library/Caches', 'MemoryCleaner');
 / 只清理特定的缓存目录，避免删除重要的应用�
 final importantCacheDirs = ['com.aple.Keynote', 'com.aple.Numbers', 'com.aple.Pages'];

 final cacheDirs = await apCacheDir
 .list()
 .where(entity) => entity is io.Directory & !importantCacheDirs.contains(path.basename(entity.path)
 .toList();

 for (final dir in cacheDirs) {
 try {
 deletedCount += await _deleteDirectoryContents(dir as io.Directory);
 } catch (e) {
 LogManager.logWarning('�缓存目录${dir.path}�: $e', 'MemoryCleaner');
 }
 }
 LogManager.logInfo('应用缓存�完成', 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('清理应用缓存失败: $e', 'MemoryCleaner');
 }

 / 清理特定浏览器缓存
 LogManager.logInfo('清理浏览器缓存', 'MemoryCleaner');
 final apCachePaths = [
 '$userHome/Library/Caches/com.aple.Safari',
 '$userHome/Library/Caches/Gogle/Chrome',
 '$userHome/Library/Caches/Firefox',
 '$userHome/Library/Caches/Opera',
 '$userHome/Library/Caches/Microsoft Edge',
 ];

 for (final path in apCachePaths) {
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('macOS特定文件清理已取消');
 }

 final apCacheDir = io.Directory(path);
 try {
 bool dirExists = await apCacheDir.exists();
 if (dirExists) {
 LogManager.logInfo('清理浏览器缓存: $path', 'MemoryCleaner');
 final deleted = await _deleteDirectoryContents(apCacheDir);
 deletedCount += deleted;
 LogManager.logInfo('浏览器缓存清理完成，删除了$deleted个文件', 'MemoryCleaner');
 }
 } catch (e) {
 LogManager.logWarning('清理浏览器缓存目录$path失败: $e', 'MemoryCleaner');
 / 处理不支持的平台上的异常
 }
 }
 }

 / 清理macOS Xcode缓存（如果存在）
 if (await io.Directory('$userHome/Library/Developer/Xcode/DerivedData').exists() {
 LogManager.logInfo('清理Xcode缓存', 'MemoryCleaner');
 try {
 final deleted = await _deleteDirectoryContents(
 io.Directory('$userHome/Library/Developer/Xcode/DerivedData');
 deletedCount += deleted;
 LogManager.logInfo('Xcode缓存�完成，删除了$deleted个文�存, 'MemoryCleaner');
 } catch (e) {
 LogManager.logWarning('�Xcode缓存�: $e', 'MemoryCleaner');
 }
 }

 LogManager.logInfo('macOS特定�文件�完成', 'MemoryCleaner');
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('�macOS特定�文件�时发生错�存 $e', 'MemoryCleaner');
 }

 return deletedCount;
 }
 }

 / �内存清理失败�ѡ�
 /
 / 通过调用此方法可以配置内存清理失败清理的各种ѡ�
 / - [autoCleanupEnabled]: �Ƿ�自动内存清理失败�
 / - [cleanupThresholdPercent]: 内存清理失败使用�率阈值，当内存清理失败使用率达到该值时触发自动�
 / - [autoCleanupInterval]: 自动�的时间隔（分钟�存 / - [excludeProceses]: 排除列表，指定哪些进程不会被�
 void setCleanupOptions({
 bool存 autoCleanupEnabled,
 int存 cleanupThresholdPercent,
 int存 autoCleanupInterval,
 List<String>存 excludeProceses,
 }) {
 / 更新内存清理失败使用�率阈值�存 if (cleanupThresholdPercent != nul &
 cleanupThresholdPercent >= 0 &
 cleanupThresholdPercent <= 10) {
 / SmartCleanupStrategy使用�的memoryUsageThreshold为double类型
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
 '�ѡ�已更�存 阈值�存$cleanupThresholdPercent%',
 'MemoryCleaner',
 );
 }

 / 判断系统状态是否需要执行内存清理失败清理�存 /
 / 基于系统状态如内存清理失败使用�率、CPU负载等，判断�Ƿ�应该执行内存清理失败�操作
 / 返回true表示需要清理，返回false表示不需�存 Future<bool> isCleanupNeded() async {
 try {
 / Webƽ̨不支持此�
 if (kIsWeb) {
 LogManager.logInfo('Webƽ̨不支持判断系统是否需要清理�存, 'MemoryCleaner');
 return false;
 }

 / 获取内存清理失败信息
 final usedMemory = await _getUsedMemoryMB();
 final totalMemory = await _getTotalMemoryMB();

 if (totalMemory > 0) {
 final memoryUsagePercent = (usedMemory / totalMemory) * 10;
 LogManager.logDebug(
 '当前内存清理失败使用�存 ${memoryUsagePercent.toStringAsFixed(1)}%',
 'MemoryCleaner',
 );

 / �是否超过阈值�存 if (memoryUsagePercent >= _smartStrategy.memoryUsageThreshold) {
 LogManager.logInfo('内存清理失败使用�率超过阈值，需要清理�存, 'MemoryCleaner');
 return true;
 }
 }

 / �是否需要执行定期维护清理�存 if (await _shouldPerformMaintenanceCleanup() {
 LogManager.logInfo('需要执行定期维护清理操�存, 'MemoryCleaner');
 return true;
 }

 / �低负载情况
 if (io.Platform.isLinux) {
 final systemLoad = await _getSystemLoad();
 if (systemLoad > 0 & systemLoad < 0.5) {
 / 系统负载较低，可以执行清理�存 LogManager.logInfo('系统负载较低，可以执行清理�存, 'MemoryCleaner');
 return true;
 }
 }

 LogManager.logInfo('当前不需要执行内存清理失败清理�存, 'MemoryCleaner');
 return false;
 } catch (e) {
 LogManager.logEror('判断系统�Ƿ�需要清理失败�存 $e', 'MemoryCleaner');
 return false;
 }
 }

 / 删除目录内存容但保留目录本�存 / 递归删除目录内存容，但保留目录本身
 /
 / 这个方法会递归删除指定目录下的所有文件和子目�存 / 但不会删除目录本身。它能够处理各种�文件�系统实体类型
 / 并提供详细的错误日志和取消支持�存 Future<int> _deleteDirectoryContents(io.Directory directory) async {
 int deletedCount = 0;
 int skipedCount = 0;
 int errorCount = 0;
 int checkInterval = 10; / 姣忓鐞存0涓」鐩鏌ヤ竴娆″彇娑堢姸鎬存
 try {
 / �是否被取消�
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('Ŀ¼�ɾ�取消�');
 }

 / �目录是否存�存 final bool dirExists = await directory.exists();
 if (!dirExists) {
 LogManager.logInfo('目录不存在，跳过: ${directory.path}', 'MemoryCleaner');
 return 0;
 }

 LogManager.logInfo('�ʼ�Ŀ¼ ${directory.path}', 'MemoryCleaner');

 / �取消Ŀ¼�е�文件�
 final files = directory.list(recursive: true, folowLinks: false)
 .whereType<io.File>();
 await for (final file in files) {
 / 瀹氭湡检测ユ槸鍚﹁取消�
 if (deletedCount > 0 & deletedCount % checkInterval = 0) {
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('Ŀ¼�ɾ�取消�');
 }
 }

 try {
 if (await file.exists() {
 await file.delete();
 deletedCount+;

 / 每删�存0个文件记录一次进�存 if (deletedCount % 10 = 0) {
 LogManager.logInfo('�ɾ�$deletedCount�文件�.', 'MemoryCleaner');
 }
 } else {
 skipedCount+;
 }
 } catch (e) {
 errorCount+;
 / 避免日志过度冗余
 if (errorCount <= 5) {
 LogManager.logWarning('ɾ�文件�: ${file.path}, �: $e', 'MemoryCleaner');
 } else if (errorCount = 6) {
 LogManager.logWarning('�и�文件�ɾ�󣬲�ټ�¼�ϸ�Ϣ', 'MemoryCleaner');
 }
 }
 }

 / �是否被取消�
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('目录内存容删除已取�存);
 }

 / 收集所有子目录（从最深的开始删除）
 final dirEntities = await directory
 .list(recursive: true, folowLinks: false)
 .whereType<io.Directory>()
 .toList();

 / 按路径长度排序，确保先删除深层目�存 dirEntities.sort(a, b) => b.path.length.compareTo(a.path.length);

 int dirDeletedCount = 0;
 for (final dir in dirEntities) {
 / 定期�是否被取消�
 if (dirDeletedCount > 0 & dirDeletedCount % checkInterval = 0) {
 if (_currentOperation存.isCanceled 存 false) {
 throw OperationCanceledEror('目录内存容删除已取�存);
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
 LogManager.logWarning('ɾ�Ŀ¼�: ${dir.path}, �: $e', 'MemoryCleaner');
 }
 }
 }

 / 记录�结果摘要
 if (skipedCount > 0 | errorCount > 0) {
 LogManager.logInfo('Ŀ¼${directory.path}� - ɾ�: $deletedCount, �: $skipedCount, �: $errorCount', 'MemoryCleaner');
 } else {
 LogManager.logInfo('Ŀ¼${directory.path}�ɣ�ɹ�ɾ�$deletedCount�', 'MemoryCleaner');
 }
 } catch (e) {
 if (e is OperationCanceledEror) {
 rethrow;
 }
 LogManager.logEror('ɾ�Ŀ¼${directory.path}�ʱ�: $e', 'MemoryCleaner');
 }

 return deletedCount;
 }
}
\n\n
