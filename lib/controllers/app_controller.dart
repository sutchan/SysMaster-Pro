// lib/controllers/app_controller.dart v1.8.162
// 应用状态控制器（T-23）：把原 _MainShellState 的全部状态与 handler 抽为无头
// ChangeNotifier，Shell 只保留编排（构建 UI / 弹窗 / 消息通道）。
//
// 拆分结构（单文件 ≤200 行规则）：
// - 本文件：全部状态字段 + 跨 mixin 抽象桩 + 具体类装配；
// - app_controller_data.dart：数据初始化、审计日志、空闲触发器；
// - app_controller_sampling.dart：进程 / 连接定时刷新 + 指标采样调度；
// - app_controller_metric_sample.dart：单次指标采样（从采样调度中拆出）；
// - app_controller_handlers.dart：清理 / 启动项 / 优化 / 快速体检动作；
// - app_controller_tasks.dart：定时维护任务 + 空闲触发编排；
// - app_controller_process.dart：进程管理（真实结束进程）；
// - app_controller_memory.dart：内存整理（真实 EmptyWorkingSet）。
//
// Dart 跨 mixin 铁律：mixin 只能访问 `on` 基类的成员，故**所有字段集中在
// 基类声明**；被其他分片调用的方法在基类声明为抽象桩，具体实现放在对应
// mixin 并加 @override。

import 'package:flutter/foundation.dart';

import '../models/system_models.dart';
import '../services/idle_trigger_service.dart';
import '../services/system_load.dart';
import 'app_controller_data.dart';
import 'app_controller_handlers.dart';
import 'app_controller_memory.dart';
import 'app_controller_metric_sample.dart';
import 'app_controller_process.dart';
import 'app_controller_sampling.dart';
import 'app_controller_tasks.dart';

export 'app_controller_data.dart' show AppControllerData;
export 'app_controller_handlers.dart' show AppControllerHandlers;
export 'app_controller_memory.dart' show AppControllerMemory;
export 'app_controller_metric_sample.dart' show AppControllerMetricSample;
export 'app_controller_process.dart' show AppControllerProcess;
export 'app_controller_sampling.dart' show AppControllerSampling;
export 'app_controller_tasks.dart' show AppControllerTasks;

/// Shell 注入的消息输出通道（SnackBar）。
///
/// 控制器不得直接持有 BuildContext / ScaffoldMessenger——那会让它无法在
/// 无头环境（测试）中构造。所有原本 `ScaffoldMessenger.of(context)` 的提示
/// 统一改走本回调。
typedef ControllerMessageSink = void Function(String message);

/// 控制器基类：持有全部状态字段，声明跨 mixin 抽象桩。
abstract class AppControllerBase extends ChangeNotifier {
  /// 设置后，动作结论经此通道以 SnackBar 形式展示。
  ControllerMessageSink? onMessage;

  /// 组件是否仍处于挂载态。dispose 后为 false，各异步链路据此收尾，
  /// 避免 ChangeNotifier.notifyListeners 的 disposed 断言触发。
  bool isActive = true;

  /// 当前导航页索引。
  int selectedIndex = 0;

  /// 指标采样是否正在进行（重入守卫，见 AppControllerMetricSample）。
  bool sampleInFlight = false;

  // 累计优化成果统计。
  //
  // T-20：初值原为 3.6 / 8.4 / 4.2，即**开机即凭空宣称已回收 3.6 GB 内存、
  // 清理 8.4 GB 磁盘、节省 4.2 秒开机时间**。现已归零——累计量只允许由
  // 真实执行成功的动作累加（目前仅内存整理，见 trimMemory）。
  double cumulativeRamReclaimedGB = 0;
  double cumulativeDiskCleanedGB = 0;
  final double bootTimeSavedSec = 0;

  // 实时指标。
  //
  // T-21：初值原为一整套编造数据（CPU 32% / 内存 18.4GB / 显存 4.2GB /
  // 磁盘 342GB / 延迟 12ms / 健康分 88），应用一启动就向用户断言了
  // 一组从未测量过的系统状态。现初始化为 [SystemMetric.unavailable]，
  // 首次真实采样成功后才逐步填充。
  SystemMetric metric = SystemMetric.unavailable;

  // 历史趋势缓存。
  //
  // T-21：原预置 10 个随机点（[22.0, 28.0, 35.0, ...]），使折线图一打开
  // 就显示一段**从未发生过的历史**。现全部置空，由真实采样逐步累积。
  final List<double> cpuHistory = <double>[];
  final List<double> ramHistory = <double>[];
  final List<double> gpuHistory = <double>[];
  final List<double> netHistory = <double>[];

  // 垃圾清理分类
  late List<CleanCategory> cleanCategories;

  // 大文件列表
  late List<LargeFileItem> largeFiles;

  // 进程列表。
  //
  // T-21：原为 `seed.processes`（9 条种子数据）。**这不是「数据不准」的问题，
  // 而是安全问题**：killProcess 会对列表中的 PID 真实调用 `Process.killPid`，
  // 而种子 PID（10420/8422/9110…）与本机任何进程无关。故初值改为空列表 +
  // processListOk 标记，由 ProcessListService 真实枚举。
  List<ProcessItem> processes = <ProcessItem>[];

  /// 进程列表是否已成功采集。为 false 时界面**不得**把空列表
  /// 渲染成「本机没有进程」或任何进程数量结论。
  bool processListOk = false;

  /// 进程列表最近一次采集结论（中文），供界面与审计日志如实展示。
  String processListMessage = '尚未枚举本机进程（列表为空不代表本机没有进程）';

  // 启动项列表
  late List<StartupItem> startupItems;

  // 网络应用与连接列表
  late List<NetworkAppUsage> networkApps;

  /// T-21：真实连接列表。初值**刻意不用** `seed.connections`。
  ///
  /// 与进程列表同构的理由，但危害性质不同：连接表是用户排查
  /// 「本机是否存在可疑外联」时的**唯一依据**。编造的指标只是数字不好看，
  /// 编造的取证表会直接导致误判（漏掉真实外联）或误报（看到不存在的外联）。
  List<NetworkConnection> connections = <NetworkConnection>[];

  /// 连接列表是否已成功采集。为 false 时界面**不得**把空列表渲染成
  /// 「本机无网络连接」（真实 Windows 上通常有 100+ 条）。
  bool connectionListOk = false;

  /// 连接列表最近一次采集结论（中文）。
  String connectionListMessage = '尚未枚举本机网络连接（列表为空不代表本机无连接）';

  // 系统优化项目
  late List<OptimizationItem> optimizations;

  // 日志记录
  late List<LogRecord> logs;

  // 定时维护任务
  late List<MaintenanceTask> tasks;

  // 智能空闲感知触发器（T-13）：真实调度服务，开关状态与触发时间由控制器持有。
  static const int idleMinutes = 15;
  static const double idleCpuLimitPercent = 10;
  late final IdleTriggerService idleTrigger = IdleTriggerService(
    idleThreshold: const Duration(minutes: idleMinutes),
    cpuLimitPercent: idleCpuLimitPercent,
    cpuProbe: SystemLoadService.cpuUsagePercent,
    onTrigger: runIdleTriggeredTasks,
  );
  bool idleTriggerEnabled = true;
  DateTime? lastIdleTriggerAt;

  // ---- 跨 mixin 抽象桩（实现见各分片）----

  /// 种子数据初始化（实现见 AppControllerData）。
  void initData();

  /// 写审计日志（实现见 AppControllerData）。
  void addLog(LogLevel level, String module, String message);

  /// 刷新用户活动基准（实现见 AppControllerData）。
  void notifyUserActivity();

  /// 启动空闲触发器（实现见 AppControllerData）。
  void startIdleTrigger();

  /// 切换导航页（实现见 AppControllerData）。
  void selectIndex(int index);

  /// 启动三类定时采样（实现见 AppControllerSampling）。
  void startMetricsSampling();

  /// 停止全部定时采样（实现见 AppControllerSampling）。
  void stopMetricsSampling();

  /// 同步刷新周期（实现见 AppControllerSampling）。
  void syncRefreshInterval(int seconds);

  /// 空闲触发：真实执行各已启用维护计划（实现见 AppControllerTasks）。
  Future<void> runIdleTriggeredTasks(String reason);

  /// 内存深度整理（实现见 AppControllerMemory）。
  Future<void> trimMemory();

  /// 单次指标采样（实现见 AppControllerMetricSample）。
  Future<void> sampleOnce();

  /// 资源释放：停止全部定时采样与空闲触发器，避免 Timer 泄漏
  ///（dispose 后仍 pending 会让测试断言失败，也会在真实运行里空转）。
  @override
  void dispose() {
    stopMetricsSampling();
    idleTrigger.stop();
    super.dispose();
  }
}

/// 应用状态控制器：ChangeNotifier + 数据 / 采样 / 动作各分片。
class AppController extends AppControllerBase
    with
        AppControllerData,
        AppControllerSampling,
        AppControllerMetricSample,
        AppControllerHandlers,
        AppControllerTasks,
        AppControllerProcess,
        AppControllerMemory {
  AppController() {
    initData();
  }
}
