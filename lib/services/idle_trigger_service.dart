// 智能空闲感知触发器 · 调度核心（纯逻辑，不依赖平台 API，便于单测）
// path: lib/services/idle_trigger_service.dart
import 'dart:async';

/// 采样当前 CPU 占用率（0~100）。
typedef CpuUsageProbe = Future<double> Function();

/// 触发回调。参数为本次触发原因（用于写入审计日志）。
typedef IdleTriggerCallback = Future<void> Function(String reason);

/// 智能空闲感知触发器（Smart Idle Trigger）。
///
/// 触发条件同时满足三项：
///  1. 用户空闲时长 ≥ [idleThreshold]（由 [notifyUserActivity] 喂入活动事件维护）；
///  2. CPU 占用率 < [cpuLimitPercent]；
///  3. 距上次触发已超过 [minTriggerGap]（节流，避免短时间内反复触发）。
///
/// 触发成功后会把活动基准重置为当前时刻，防止条件持续成立时连续触发。
class IdleTriggerService {
  /// CPU 采样探针。
  final CpuUsageProbe cpuProbe;

  /// 触发回调。
  final IdleTriggerCallback onTrigger;

  /// 判定“用户空闲”的阈值时长。
  final Duration idleThreshold;

  /// 允许触发时的 CPU 占用率上限（%）。
  final double cpuLimitPercent;

  /// 条件检查间隔。
  final Duration checkInterval;

  /// 两次触发的最小间隔（节流窗口）。
  final Duration minTriggerGap;

  Timer? _timer;
  DateTime _lastActivity = DateTime.now();
  DateTime? _lastTriggerAt;
  bool _checking = false;

  IdleTriggerService({
    required this.cpuProbe,
    required this.onTrigger,
    this.idleThreshold = const Duration(minutes: 15),
    this.cpuLimitPercent = 10,
    this.checkInterval = const Duration(seconds: 30),
    this.minTriggerGap = const Duration(hours: 1),
  });

  /// 服务是否处于运行（已启用）状态。
  bool get isRunning => _timer != null;

  /// 当前已持续空闲的时长。
  Duration get idleFor => DateTime.now().difference(_lastActivity);

  /// 上次触发时间，未触发过为 null。
  DateTime? get lastTriggerAt => _lastTriggerAt;

  /// 启动（等价于用户打开开关）。重复调用安全。
  void start() {
    if (_timer != null) return;
    // 启动即视为“刚刚活动”，避免开机瞬间因空闲时长累积而误触发。
    _lastActivity = DateTime.now();
    _timer = Timer.periodic(checkInterval, (_) => _check());
  }

  /// 停止（等价于用户关闭开关）。重复调用安全。
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// 释放资源，需在宿主 State.dispose 中调用。
  void dispose() => stop();

  /// 供全局键盘/指针事件调用，刷新空闲基准。
  void notifyUserActivity() {
    _lastActivity = DateTime.now();
  }

  Future<void> _check() async {
    // 守卫：重入保护 + 空闲时长不足直接返回。
    if (_checking) return;
    if (idleFor < idleThreshold) return;

    final last = _lastTriggerAt;
    if (last != null && DateTime.now().difference(last) < minTriggerGap) return;

    _checking = true;
    try {
      final cpu = await cpuProbe();
      if (cpu >= cpuLimitPercent) return;
      // 采样期间可能发生用户活动，需二次确认。
      if (idleFor < idleThreshold) return;

      final reason = '空闲 ${idleFor.inMinutes} 分钟且 CPU ${cpu.toStringAsFixed(1)}%';
      _lastTriggerAt = DateTime.now();
      // 重置活动基准，避免条件持续成立时连续触发。
      _lastActivity = DateTime.now();
      await onTrigger(reason);
    } catch (_) {
      // 触发链路异常不应影响定时器后续运行。
    } finally {
      _checking = false;
    }
  }
}
