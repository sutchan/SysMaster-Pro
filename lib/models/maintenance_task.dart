// 文件名:maintenance_task.dart
// 版本: 1.0.8
// 更新日期: 2025-12-03
// 作者: Sut
// 描述: 维护任务相关数据类型
import 'dart:core';
// 维护任务类型
class MaintenanceTask {
  // 任务ID
  final String id;
  // 任务名称
  final String name;
  // 任务描述
  final String description;
  // 任务类型
  final TaskType type;
  // 任务执行参数
  final Map<String, dynamic> parameters;
  // 任务调度瑙勫垯
  final TaskSchedule schedule;
  // 任务优先级绾
  final TaskPriority priority;
  // 任务状态
  final TaskStatus status;
  // 依赖的换鍔D鍒楄
  final List<String> dependencies;
  // 创建时间
  final DateTime createdAt;
  // 最鍚庢洿鏂版椂闂
  final DateTime updatedAt;
  // 最鍚庢墽琛屾椂闂
  final DateTime lastExecutedAt;
  // 执行娆暟
  final int executionCount;
  // 鎴愬姛执行娆暟
  final int successCount;
  // 错误执行娆暟
  final int failureCount;
  MaintenanceTask({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.parameters,
    required this.schedule,
    required this.priority,
    required this.status,
    required this.dependencies,
    required this.createdAt,
    required this.updatedAt,
    this.lastExecutedAt,
    this.executionCount = 0,
    this.successCount = 0,
    this.failureCount = 0,
  });
}
// 任务创建请求
class TaskCreateRequest {
  // 任务名称
  final String name;
  // 任务描述
  final String description;
  // 任务类型
  final TaskType type;
  // 任务执行参数
  final Map<String, dynamic> parameters;
  // 任务调度瑙勫垯
  final TaskSchedule schedule;
  // 任务优先级绾
  final TaskPriority priority;
  // 依赖的换鍔D鍒楄
  final List<String> dependencies;
  TaskCreateRequest({
    required this.name,
    required this.description,
    required this.type,
    required this.parameters,
    required this.schedule,
    required this.priority,
    this.dependencies = const [],
  });
}
// 任务更新请求
class TaskUpdateRequest {
  // 任务名称
  final String name;
  // 任务描述
  final String description;
  // 任务执行参数
  final Map<String, dynamic> parameters;
  // 任务调度瑙勫垯
  final TaskSchedule schedule;
  // 任务优先级绾
  final TaskPriority priority;
  // 任务状态
  final TaskStatus status;
  // 依赖的换鍔D鍒楄
  final List<String> dependencies;
  TaskUpdateRequest({
    this.name,
    this.description,
    this.parameters,
    this.schedule,
    this.priority,
    this.status,
    this.dependencies,
  });
}
// 任务绛涢夋潯浠
class TaskFilter {
  // 任务类型
  final TaskType type;
  // 任务状态
  final TaskStatus status;
  // 任务优先级绾
  final TaskPriority priority;
  // 关键璇嶆悳绱
  final String keyword;
  // 开始垱寤烘椂闂
  final DateTime createdAtFrom;
  // 结束创建时间
  final DateTime createdAtTo;
  TaskFilter({
    this.type,
    this.status,
    this.priority,
    this.keyword,
    this.createdAtFrom,
    this.createdAtTo,
  });
}
// 任务执行结果
class TaskExecutionResult {
  // 执行ID
  final String executionId;
  // 任务ID
  final String taskId;
  // 执行状态
  final ExecutionStatus status;
  // 执行寮濮嬫椂闂
  final DateTime startTime;
  // 执行结束时间
  final DateTime endTime;
  // 执行耗时
  final Duration duration;
  // 执行结果数据
  final Map<String, dynamic> resultData;
  // 执行鏃織
  final List<ExecutionLog> logs;
  // 错误信息锛堝鏋滄墽琛屽璐級
  final String errorMessage;
  TaskExecutionResult({
    required this.executionId,
    required this.taskId,
    required this.status,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.resultData,
    required this.logs,
    this.errorMessage,
  });
}
// 任务执行历史
class TaskExecutionHistory {
  // 执行ID
  final String executionId;
  // 任务ID
  final String taskId;
  // 任务名称
  final String taskName;
  // 执行状态
  final ExecutionStatus status;
  // 执行寮濮嬫椂闂
  final DateTime startTime;
  // 执行结束时间
  final DateTime endTime;
  // 执行耗时
  final Duration duration;
  // 执行结果鎽樿
  final String resultSummary;
  TaskExecutionHistory({
    required this.executionId,
    required this.taskId,
    required this.taskName,
    required this.status,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.resultSummary,
  });
}
// 任务执行鏃織
class ExecutionLog {
  // 鏃織时间
  final DateTime timestamp;
  // 鏃織级别
  final LogLevel level;
  // 鏃織娑堟伅
  final String message;
  // 鏃織详情
  final String details;
  ExecutionLog({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });
}
// 任务类型枚举
enum TaskType {
  // 系统清理任务
  systemCleanup,
  // 内存优化任务
  memoryOptimization,
  // 磁盘纰庣墖鏁寸悊任务
  diskDefragmentation,
  // 系统更新妫鏌换鍔
  systemUpdateCheck,
  // 鑷畾涔夎剼最墽琛屼换鍔
  customScript,
}
// 任务优先级绾灇涓
enum TaskPriority {
  // 浣庝紭全堢骇
  low,
  // 姝父优先级绾
  normal,
  // 楂樹紭全堢骇
  high,
  // 瀹炴椂优先级绾
  realtime,
}
// 任务鐘舵佹灇涓
enum TaskStatus {
  // 宸茬鐢
  disabled,
  // 宸插惎鐢
  enabled,
  // 宸插垹闄
  deleted,
}
// 执行鐘舵佹灇涓
enum ExecutionStatus {
  // 执行涓
  running,
  // 执行鎴愬姛
  succeeded,
  // 执行错误
  failed,
  // 宸插彇娑
  canceled,
  // 宸茶秴鏃
  timedOut,
}
// 鏃織级别枚举
enum LogLevel {
  // 璋冭瘯信息
  debug,
  // 鏅氫俊鎭
  info,
  // 璀憡信息
  warning,
  // 错误信息
  error,
  // 鑷村懡错误
  critical,
}
// 任务调度瑙勫垯鎶借薄类
abstract class TaskSchedule {
  // 调度类型
  final ScheduleType type;
  // 调度描述
  final String description;
  TaskSchedule({
    required this.type,
    required this.description,
  });
}
// 涓娆墽琛岃皟搴
class OneTimeSchedule extends TaskSchedule {
  // 执行时间
  final DateTime executeAt;
  OneTimeSchedule({
    required this.executeAt,
  }) : super(
          type: ScheduleType.oneTime,
          description: '涓娆墽琛 $executeAt',
        );
}
// 姣忔棩执行调度
class DailySchedule extends TaskSchedule {
  // 执行时间锛堝皬鏃讹級
  final int hour;
  // 执行时间锛堝垎閽燂級
  final int minute;
  // 执行时间锛堢锛
  final int second;
  DailySchedule({
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.daily,
          description: '姣忔棩执行: $hour:$minute:$second',
        );
}
// 姣忓懆执行调度
class WeeklySchedule extends TaskSchedule {
  // 执行鏄熸湡鍑狅紙0-6锛琛鏄熸湡鏃級
  final List<int> weekdays;
  // 执行时间锛堝皬鏃讹級
  final int hour;
  // 执行时间锛堝垎閽燂級
  final int minute;
  // 执行时间锛堢锛
  final int second;
  WeeklySchedule({
    required this.weekdays,
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.weekly,
          description: '姣忓懆执行: ${weekdays.join(', ')} $hour:$minute:$second',
        );
}
// 姣忔湀执行调度
class MonthlySchedule extends TaskSchedule {
  // 执行鏃湡锛-31锛
  final List<int> days;
  // 执行时间锛堝皬鏃讹級
  final int hour;
  // 执行时间锛堝垎閽燂級
  final int minute;
  // 执行时间锛堢锛
  final int second;
  MonthlySchedule({
    required this.days,
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.monthly,
          description: '姣忔湀执行: ${days.join(', ')} $hour:$minute:$second',
        );
}
// 鑷畾涔夐棿闅旀墽琛岃皟搴
class IntervalSchedule extends TaskSchedule {
  // 执行间隔锛堟绉掞級
  final int intervalMs;
  // 寮濮嬫墽琛屾椂闂
  final DateTime startTime;
  // 结束执行时间
  final DateTime endTime;
  IntervalSchedule({
    required this.intervalMs,
    this.startTime,
    this.endTime,
  }) : super(
          type: ScheduleType.interval,
          description: '间隔执行: ${intervalMs}ms',
        );
}
// 系统事件瑙彂调度
class SystemEventSchedule extends TaskSchedule {
  // 瑙彂事件类型
  final SystemEventType eventType;
  // 事件瑙彂条件
  final Map<String, dynamic> conditions;
  SystemEventSchedule({
    required this.eventType,
    this.conditions,
  }) : super(
          type: ScheduleType.systemEvent,
          description: '系统事件瑙彂: $eventType',
        );
}
// 调度类型枚举
enum ScheduleType {
  // 涓娆墽琛
  oneTime,
  // 姣忔棩执行
  daily,
  // 姣忓懆执行
  weekly,
  // 姣忔湀执行
  monthly,
  // 鑷畾涔夐棿闅旀墽琛
  interval,
  // 系统事件瑙彂
  systemEvent,
}
// 系统事件类型枚举
enum SystemEventType {
  // 系统启动鏃
  systemStartup,
  // 系统绌洪棽鏃
  systemIdle,
  // 磁盘绌洪棿涓嶈冻鏃
  lowDiskSpace,
  // 内存使用鐜囪繃楂樻椂
  highMemoryUsage,
  // 系统更新瀹屾垚鏃
  systemUpdateCompleted,
}
