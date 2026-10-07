// 网络延迟探测 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/ping_service.dart v1.8.157
//
// ## 为什么需要这个服务
//
// 本项目头号反模式是「**虚假成功提示**」：UI 宣称完成了某项测量或操作，
// 但代码路径中**不存在任何产生该结论的真实系统调用**。网络页的
// `_runPingTest` 曾是典型：仅 `await Future.delayed` 转圈 900ms，然后用
// `DateTime.now().millisecond % 8` 编一个 8~15ms 的「延迟」并宣称
// 「测速完成：网关 1ms · DNS 3ms · 主干网 Xms (优异)」。
//
// 本服务只做一件事：**真实发出 ICMP 探测包并解析真实往返时延**。
// 探测失败时如实返回失败原因，绝不回退到占位数值。
export 'ping_service_web.dart'
    if (dart.library.io) 'ping_service_io.dart';