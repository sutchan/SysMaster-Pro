/ 文件鍚? maintenance_task.dart
// 版本: 1.0.8
// 更新日期: 2025-12-03
// 作者? Sut
// 描述: 维护任务鐩稿叧数据类型
import 'dart:core';
// 维护任务类型
class MaintenanceTask {
  // 任务ID
  final String id;
  // 任务鍚嶇О
  final String name;
  // 任务描述
  final String description;
  // 任务绫诲瀷
  final TaskType type;
  // 任务鎵ц参数
  final Map<String, dynamic> parameters;
  // 任务璋冨害瑙勫垯
  final TaskSchedule schedule;
  // 任务浼樺厛绾?
  final TaskPriority priority;
  // 任务状态
  final TaskStatus status;
  // 渚濊禆鐨勪换鍔D鍒楄〃
  final List<String> dependencies;
  // 创建时间
  final DateTime createdAt;
  // 鏈€鍚庢洿鏂版椂闂?
  final DateTime updatedAt;
  // 鏈€鍚庢墽琛屾椂闂?
  final DateTime? lastExecutedAt;
  // 鎵ц娆℃暟
  final int executionCount;
  // 鎴愬姛鎵ц娆℃暟
  final int successCount;
  // 错误鎵ц娆℃暟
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
// 任务创建璇锋眰
class TaskCreateRequest {
  // 任务鍚嶇О
  final String name;
  // 任务描述
  final String description;
  // 任务绫诲瀷
  final TaskType type;
  // 任务鎵ц参数
  final Map<String, dynamic> parameters;
  // 任务璋冨害瑙勫垯
  final TaskSchedule schedule;
  // 任务浼樺厛绾?
  final TaskPriority priority;
  // 渚濊禆鐨勪换鍔D鍒楄〃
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
// 任务更新璇锋眰
class TaskUpdateRequest {
  // 任务鍚嶇О
  final String? name;
  // 任务描述
  final String? description;
  // 任务鎵ц参数
  final Map<String, dynamic>? parameters;
  // 任务璋冨害瑙勫垯
  final TaskSchedule? schedule;
  // 任务浼樺厛绾?
  final TaskPriority? priority;
  // 任务状态
  final TaskStatus? status;
  // 渚濊禆鐨勪换鍔D鍒楄〃
  final List<String>? dependencies;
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
// 任务绛涢€夋潯浠?
class TaskFilter {
  // 任务绫诲瀷
  final TaskType? type;
  // 任务状态
  final TaskStatus? status;
  // 任务浼樺厛绾?
  final TaskPriority? priority;
  // 鍏抽敭璇嶆悳绱?
  final String? keyword;
  // 寮€濮嬪垱寤烘椂闂?
  final DateTime? createdAtFrom;
  // 缁撴潫创建时间
  final DateTime? createdAtTo;
  TaskFilter({
    this.type,
    this.status,
    this.priority,
    this.keyword,
    this.createdAtFrom,
    this.createdAtTo,
  });
}
// 任务鎵ц结果
class TaskExecutionResult {
  // 鎵цID
  final String executionId;
  // 任务ID
  final String taskId;
  // 鎵ц状态
  final ExecutionStatus status;
  // 鎵ц寮€濮嬫椂闂?
  final DateTime startTime;
  // 鎵ц缁撴潫时间
  final DateTime endTime;
  // 鎵ц鑰楁椂
  final Duration duration;
  // 鎵ц结果数据
  final Map<String, dynamic> resultData;
  // 鎵ц鏃ュ織
  final List<ExecutionLog> logs;
  // 閿欒信息锛堝鏋滄墽琛屽け璐ワ級
  final String? errorMessage;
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
// 任务鎵ц历史
class TaskExecutionHistory {
  // 鎵цID
  final String executionId;
  // 任务ID
  final String taskId;
  // 任务鍚嶇О
  final String taskName;
  // 鎵ц状态
  final ExecutionStatus status;
  // 鎵ц寮€濮嬫椂闂?
  final DateTime startTime;
  // 鎵ц缁撴潫时间
  final DateTime endTime;
  // 鎵ц鑰楁椂
  final Duration duration;
  // 鎵ц结果鎽樿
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
// 任务鎵ц鏃ュ織
class ExecutionLog {
  // 鏃ュ織时间
  final DateTime timestamp;
  // 鏃ュ織绾у埆
  final LogLevel level;
  // 鏃ュ織娑堟伅
  final String message;
  // 鏃ュ織璇︽儏
  final String? details;
  ExecutionLog({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });
}
// 任务绫诲瀷鏋氫妇
enum TaskType {
  // 系统清理任务
  systemCleanup,
  // 内存优化任务
  memoryOptimization,
  // 磁盘纰庣墖鏁寸悊任务
  diskDefragmentation,
  // 系统更新妫€鏌ヤ换鍔?
  systemUpdateCheck,
  // 鑷畾涔夎剼鏈墽琛屼换鍔?
  customScript,
}
// 任务浼樺厛绾ф灇涓?
enum TaskPriority {
  // 浣庝紭鍏堢骇
  low,
  // 姝ｅ父浼樺厛绾?
  normal,
  // 楂樹紭鍏堢骇
  high,
  // 瀹炴椂浼樺厛绾?
  realtime,
}
// 任务鐘舵€佹灇涓?
enum TaskStatus {
  // 宸茬鐢?
  disabled,
  // 宸插惎鐢?
  enabled,
  // 宸插垹闄?
  deleted,
}
// 鎵ц鐘舵€佹灇涓?
enum ExecutionStatus {
  // 鎵ц涓?
  running,
  // 鎵ц鎴愬姛
  succeeded,
  // 鎵ц错误
  failed,
  // 宸插彇娑?
  canceled,
  // 宸茶秴鏃?
  timedOut,
}
// 鏃ュ織绾у埆鏋氫妇
enum LogLevel {
  // 璋冭瘯信息
  debug,
  // 鏅€氫俊鎭?
  info,
  // 璀﹀憡信息
  warning,
  // 閿欒信息
  error,
  // 鑷村懡閿欒
  critical,
}
// 任务璋冨害瑙勫垯鎶借薄类
abstract class TaskSchedule {
  // 璋冨害绫诲瀷
  final ScheduleType type;
  // 璋冨害描述
  final String description;
  TaskSchedule({
    required this.type,
    required this.description,
  });
}
// 涓€娆℃€ф墽琛岃皟搴?
class OneTimeSchedule extends TaskSchedule {
  // 鎵ц时间
  final DateTime executeAt;
  OneTimeSchedule({
    required this.executeAt,
  }) : super(
          type: ScheduleType.oneTime,
          description: '涓€娆℃€ф墽琛? $executeAt',
        );
}
// 姣忔棩鎵ц璋冨害
class DailySchedule extends TaskSchedule {
  // 鎵ц时间锛堝皬鏃讹級
  final int hour;
  // 鎵ц时间锛堝垎閽燂級
  final int minute;
  // 鎵ц时间锛堢锛?
  final int second;
  DailySchedule({
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.daily,
          description: '姣忔棩鎵ц: $hour:$minute:$second',
        );
}
// 姣忓懆鎵ц璋冨害
class WeeklySchedule extends TaskSchedule {
  // 鎵ц鏄熸湡鍑狅紙0-6锛?琛ㄧず鏄熸湡鏃ワ級
  final List<int> weekdays;
  // 鎵ц时间锛堝皬鏃讹級
  final int hour;
  // 鎵ц时间锛堝垎閽燂級
  final int minute;
  // 鎵ц时间锛堢锛?
  final int second;
  WeeklySchedule({
    required this.weekdays,
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.weekly,
          description: '姣忓懆鎵ц: ${weekdays.join(', ')} $hour:$minute:$second',
        );
}
// 姣忔湀鎵ц璋冨害
class MonthlySchedule extends TaskSchedule {
  // 鎵ц鏃ユ湡锛?-31锛?
  final List<int> days;
  // 鎵ц时间锛堝皬鏃讹級
  final int hour;
  // 鎵ц时间锛堝垎閽燂級
  final int minute;
  // 鎵ц时间锛堢锛?
  final int second;
  MonthlySchedule({
    required this.days,
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.monthly,
          description: '姣忔湀鎵ц: ${days.join(', ')} $hour:$minute:$second',
        );
}
// 鑷畾涔夐棿闅旀墽琛岃皟搴?
class IntervalSchedule extends TaskSchedule {
  // 鎵ц闂撮殧锛堟绉掞級
  final int intervalMs;
  // 寮€濮嬫墽琛屾椂闂?
  final DateTime? startTime;
  // 缁撴潫鎵ц时间
  final DateTime? endTime;
  IntervalSchedule({
    required this.intervalMs,
    this.startTime,
    this.endTime,
  }) : super(
          type: ScheduleType.interval,
          description: '闂撮殧鎵ц: ${intervalMs}ms',
        );
}
// 系统浜嬩欢瑙﹀彂璋冨害
class SystemEventSchedule extends TaskSchedule {
  // 瑙﹀彂浜嬩欢绫诲瀷
  final SystemEventType eventType;
  // 浜嬩欢瑙﹀彂条件
  final Map<String, dynamic>? conditions;
  SystemEventSchedule({
    required this.eventType,
    this.conditions,
  }) : super(
          type: ScheduleType.systemEvent,
          description: '系统浜嬩欢瑙﹀彂: $eventType',
        );
}
// 璋冨害绫诲瀷鏋氫妇
enum ScheduleType {
  // 涓€娆℃€ф墽琛?
  oneTime,
  // 姣忔棩鎵ц
  daily,
  // 姣忓懆鎵ц
  weekly,
  // 姣忔湀鎵ц
  monthly,
  // 鑷畾涔夐棿闅旀墽琛?
  interval,
  // 系统浜嬩欢瑙﹀彂
  systemEvent,
}
// 系统浜嬩欢绫诲瀷鏋氫妇
enum SystemEventType {
  // 系统启动鏃?
  systemStartup,
  // 系统绌洪棽鏃?
  systemIdle,
  // 磁盘绌洪棿涓嶈冻鏃?
  lowDiskSpace,
  // 内存浣跨敤鐜囪繃楂樻椂
  highMemoryUsage,
  // 系统更新瀹屾垚鏃?
  systemUpdateCompleted,
}
