// 平台调用结果封装（T-19：平台调用层失败可见性治理）
// path: lib/services/platform_call_result.dart v1.8.156
//
// ## 为什么需要这个类型
//
// 本仓库的头号反模式是「**静默回退占位数据**」：平台调用（PowerShell /
// Windows API）失败时被 `catch` 成默认值或占位数据，UI 上看起来一切正常，
// 用户无从分辨「读到的是真实数据」还是「读不到所以填了演示数据」。
// 已实证的三个案例：
//
// 1. `hardware_service_io` 的 `G(){catch{return ''}}` 让主板 / OS 采集恒为空，
//    而「关于」页长期显示占位数据且无任何异常日志；
// 2. `memory_trim_io` 把权限失败报成「释放不足 0.01GB」（已修，见 T-16）；
// 3. `maintenance_executor` 的 `junkCleanup` 硬编码 `freedGB: 0.85`，
//    让累计看板凭空增长（已修，见 T-20）。
//
// ## 三态语义（强制）
//
// 平台调用**必须**区分三种状态，调用方也**必须**处理失败分支：
//
// | 状态 | 含义 | UI 应有表现 |
// | :--- | :--- | :--- |
// | [PlatformCallStatus.ok] | 真实读到数据 | 正常展示 |
// | [PlatformCallStatus.fallback] | 读到部分数据，但有字段回退占位 | **警示条说明哪些字段不可信** |
// | [PlatformCallStatus.failed] | 完全没读到 | **显著错误提示，禁止展示占位数据冒充实测** |
//
// ## 强制约束（新增平台调用时务必遵守）
//
// - ❌ 禁止 `catch (_) { return 默认值; }` 后让调用方无法分辨；
// - ❌ 禁止把 `failed` 折叠成 `ok` + 占位数据（这是 T-12 缺陷复发的路径）；
// - ✅ 失败必须携带**人类可读的 [message]**，直接可用于 SnackBar / InfoBar；
// - ✅ 部分字段回退时用 [PlatformCallResult.fallback] 并在 [degradedFields]
//   列出不可信字段名，由UI 显式渲染警示。
library;

/// 平台调用状态。
enum PlatformCallStatus {
  /// 真实采集成功，数据完全可信。
  ok,

  /// 部分成功：拿到部分真实数据，但部分字段回退到了占位值。
  /// 调用方**必须**把 [PlatformCallResult.degradedFields] 展示给用户。
  fallback,

  /// 完全失败：未读到任何真实数据。
  /// 调用方**禁止**把占位数据当实测值展示，应显示错误原因。
  failed,
}

/// 平台调用统一结果封装。
///
/// 用法（以硬件采集为例）：
/// ```dart
/// final PlatformCallResult<HardwareSpec> r = await HardwareService.collect();
/// switch (r.status) {
///   case PlatformCallStatus.ok:
///     render(r.requireValue);          // 真实数据
///   case PlatformCallStatus.fallback:
///     render(r.requireValue);          // 真实 + 占位混合
///     showWarning('以下字段未能实测：${r.degradedFields.join("、")}');
///   case PlatformCallStatus.failed:
///     showError(r.message);             // 不 render 占位数据
/// }
/// ```
class PlatformCallResult<T> {
  /// 三态之一。调用方应据此分支，而非依赖默认值。
  final PlatformCallStatus status;

  /// 采集到的数据。[status] 为 [PlatformCallStatus.failed] 时为 `null`。
  final T? value;

  /// 人类可读结论：成功为数据摘要，失败为**具体原因**（可直接展示）。
  final String message;

  /// 回退到占位值的字段名列表（仅 [PlatformCallStatus.fallback] 非空）。
  /// UI 应据此渲染「以下数据为演示占位值，非实测」的警示。
  final List<String> degradedFields;

  const PlatformCallResult._({
    required this.status,
    required this.value,
    required this.message,
    this.degradedFields = const <String>[],
  });

  /// 采集成功，数据完全可信。
  factory PlatformCallResult.success(T value, {String? message}) {
    return PlatformCallResult._(
      status: PlatformCallStatus.ok,
      value: value,
      message: message ?? '采集成功',
    );
  }

  /// 部分成功：数据可用，但 [degradedFields] 中的字段为占位值。
  ///
  /// [degradedFields] **不得为空**——若无法指出哪些字段不可信，说明这不是
  /// 「部分成功」，应改用 [PlatformCallResult.failed]。
  factory PlatformCallResult.fallback(
    T value,
    List<String> degradedFields, {
    String? message,
  }) {
    assert(degradedFields.isNotEmpty, 'fallback 必须指明退化的字段名');
    return PlatformCallResult._(
      status: PlatformCallStatus.fallback,
      value: value,
      message: message ?? '部分字段未能实测，已回退为演示占位值',
      degradedFields: List<String>.unmodifiable(degradedFields),
    );
  }

  /// 完全失败。[reason] 必须是能直接展示给用户的具体原因。
  factory PlatformCallResult.failed(String reason) {
    return PlatformCallResult._(
      status: PlatformCallStatus.failed,
      value: null,
      message: reason,
    );
  }

  /// 是否为完全成功（无任何退化字段）。
  bool get isOk => status == PlatformCallStatus.ok;

  /// 是否失败（未读到任何真实数据）。
  bool get isFailed => status == PlatformCallStatus.failed;

  /// 是否需要向用户展示警示（部分退化或完全失败）。
  bool get needsUserWarning => status != PlatformCallStatus.ok;

  /// 取数据；失败时抛 [StateError]，防止占位数据被误当实测值使用。
  ///
  /// 仅在调用方已按 `status` 分支处理过 [PlatformCallStatus.failed] 的
  /// 前提下调用；否则视为编程错误。
  T get requireValue {
    final T? v = value;
    if (v == null) {
      throw StateError('PlatformCallResult 为 failed 状态，不可取值：$message');
    }
    return v;
  }

  /// 取数据，失败时返回 [orElse]。仅用于**明确不关心失败**的降级场景
  /// （如非关键指标采样），关键路径禁止使用。
  T valueOr(T orElse) => value ?? orElse;

  @override
  String toString() {
    final String base = 'PlatformCallResult(${status.name}, "$message")';
    if (degradedFields.isEmpty) return base;
    return '$base 退化字段: ${degradedFields.join("、")}';
  }
}