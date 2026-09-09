/// 所有 service 层类的统一最小契约。
///
/// 设计约定见 [docs/ARCHITECTURE.md]：
/// - 新创建的 service 必须 `extends BaseService` 并实现 [initialize] / [close]。
/// - 既有 service 沿用"童子军法则"：仅在被改动时顺势迁移到该契约，不做大爆炸重构。
/// - [initialize] 在 service 首次使用前调用（如启动定时采集、注册监听）。
/// - [close] 在应用退出或 service 弃用时调用，用于释放定时器、流订阅、文件句柄等资源，
///   避免资源泄漏（参见 performance_monitor / network_monitor 的闪退修复）。
abstract class BaseService {
  /// 初始化 service。默认空实现，子类按需覆写。
  Future<void> initialize() async {}

  /// 释放 service 占用的资源。默认空实现，子类按需覆写。
  Future<void> close() async {}
}
