/// 一键优化流程状态机
/// 管理多步骤优化流程的当前状态、进度和每步状态。
/// 纯 Dart 实现，无 Flutter 依赖，可直接单元测试。
library;

/// 步骤状态
enum StepStatus {
  /// 待执行
  pending,

  /// 执行中
  active,

  /// 已完成
  done,
}

/// 一键优化流程状态机
///
/// 管理 N 个步骤的执行状态，支持逐步推进、查询每步状态和整体进度。
class OptimizeProgressStateMachine {
  /// 总步骤数
  final int totalSteps;

  int _currentStep = 0;
  bool _isCompleted = false;

  /// 创建状态机
  ///
  /// [totalSteps] 总步骤数，必须大于 0
  OptimizeProgressStateMachine({required this.totalSteps})
    : assert(totalSteps > 0, 'totalSteps must be greater than 0');

  /// 当前步骤索引（0-based）
  int get currentStep => _currentStep;

  /// 是否全部完成
  bool get isCompleted => _isCompleted;

  /// 整体进度（0.0 - 1.0）
  ///
  /// 执行中时进度为 (currentStep + 0.5) / totalSteps，
  /// 完成时进度为 1.0。
  double get progress {
    if (_isCompleted) return 1.0;
    if (_currentStep >= totalSteps) return 1.0;
    return (_currentStep + 0.5) / totalSteps;
  }

  /// 进度百分比（0-100）
  int get progressPercent => (progress * 100).round();

  /// 获取指定步骤的状态
  ///
  /// [index] 步骤索引（0-based）
  StepStatus getStepStatus(int index) {
    if (index < 0 || index >= totalSteps) {
      // 用 RangeError.range 而非 RangeError.index：后者的 indexable 参数需要
      // `length` getter，传 this 会在构造错误对象时再抛 NoSuchMethodError。
      throw RangeError.range(
        index,
        0,
        totalSteps - 1,
        'index',
        'Step index out of range',
      );
    }
    if (_isCompleted) return StepStatus.done;
    if (index < _currentStep) return StepStatus.done;
    if (index == _currentStep) return StepStatus.active;
    return StepStatus.pending;
  }

  /// 所有步骤的状态列表
  List<StepStatus> get allStepStatus =>
      List.generate(totalSteps, (i) => getStepStatus(i));

  /// 已完成的步骤数
  int get completedSteps {
    if (_isCompleted) return totalSteps;
    return _currentStep.clamp(0, totalSteps);
  }

  /// 推进到下一步
  ///
  /// 返回是否成功推进（已完成时返回 false）
  bool advance() {
    if (_isCompleted) return false;
    if (_currentStep < totalSteps - 1) {
      _currentStep++;
      return true;
    }
    // 最后一步推进后标记完成
    _currentStep = totalSteps;
    _isCompleted = true;
    return true;
  }

  /// 直接标记为全部完成
  void complete() {
    _currentStep = totalSteps;
    _isCompleted = true;
  }

  /// 重置到初始状态
  void reset() {
    _currentStep = 0;
    _isCompleted = false;
  }

  /// 当前步骤的显示文本（如 "1/5"）
  String get currentStepLabel {
    if (_isCompleted) return '完成';
    return '${_currentStep + 1}/$totalSteps';
  }

  /// 当前步骤标题
  String get title {
    if (_isCompleted) return '优化完成';
    return '正在优化系统…（$currentStepLabel）';
  }
}
