// 自启动项采集 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/startup_service.dart v1.8.164
//
// ## 为什么需要这个服务（T-21 收尾）
//
// 启动项页此前展示的全部是 `lib/mock/seed_data.dart` 的 6 条种子数据，
// 且每行断言了**具体事实**——「发布者: Valve Corp」「路径:
// C:\Program Files (x86)\Steam\steam.exe」「+2.8s 开机延迟」。这些条目
// 与用户本机毫无关系（作者机器上的 Steam / Spotify / Docker），`bootDelaySeconds`
// 也从未测量过；用户据此判断该禁用哪些程序会**误判本机自启构成**。
//
// 现接入真实来源：注册表 Run / RunOnce（HKCU / HKLM + Wow6432Node）、
// 启动文件夹、计划任务（Logon 触发）、系统服务（Automatic 启动）。
// 与进程列表同理：**Web 桩必须返回 ok=false，绝不可返回种子数据**。
import '../models/startup_item.dart';

export 'startup_service_web.dart'
    if (dart.library.io) 'startup_service_io.dart';

// export 只向消费方暴露名字，不会引入本文件自身作用域；
// 而 [StartupListService] 需要直接调用平台实现，故再 import 一次。
import 'startup_service_web.dart'
    if (dart.library.io) 'startup_service_io.dart';

/// 一次自启动项枚举的结果报告。
class StartupListResult {
  /// 真实枚举到的自启动项。采集失败时为空列表。
  final List<StartupItem> items;

  /// 是否采集成功。false 时 [message] 说明原因，UI 不得把空列表
  /// 渲染成「本机没有自启动项」。
  final bool ok;

  /// 中文结论，用于写入审计日志与界面提示。
  final String message;

  const StartupListResult({
    required this.items,
    required this.ok,
    required this.message,
  });
}

/// 采集失败时的统一结果（绝不用空列表冒充「没有自启动项」）。
const StartupListResult kStartupListUnavailable = StartupListResult(
  items: <StartupItem>[],
  ok: false,
  message: '自启动项尚未采集成功：当前展示的不是本机真实自启项',
);
