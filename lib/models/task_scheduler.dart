// 鏂囦欢鍚? task_scheduler.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 浠诲姟璋冨害鐩稿叧妯″瀷瀹氫箟

import 'package:flutter/material.dart'; // 瀵煎叆TimeOfDay

/// 浠诲姟璋冨害绫诲瀷鏋氫妇
enum TaskScheduleType {
  daily,      // 姣忓ぉ
  weekly,     // 姣忓懆
  monthly,    // 姣忔湀
  once,       // 涓€娆℃€?  onLogon,    // 鐧诲綍鏃?  onStartup,  // 鍚姩鏃?}

/// 浠诲姟鎵ц鏃ユ湡鏋氫妇
enum TaskDay {
  monday,    // 鍛ㄤ竴
  tuesday,   // 鍛ㄤ簩
  wednesday, // 鍛ㄤ笁
  thursday,  // 鍛ㄥ洓
  friday,    // 鍛ㄤ簲
  saturday,  // 鍛ㄥ叚
  sunday,    // 鍛ㄦ棩
}

/// 浠诲姟璋冨害妯″瀷
class TaskSchedule {
  final TaskScheduleType type;       // 璋冨害绫诲瀷
  final List<TaskDay> days;          // 鎵ц鏃ユ湡锛堜粎閫傜敤浜庢瘡鍛級
  final TimeOfDay time;              // 鎵ц鏃堕棿
  final int monthDay;                // 姣忔湀鎵ц鏃ユ湡锛堜粎閫傜敤浜庢瘡鏈堬級
  final bool runAsAdministrator;     // 鏄惁浠ョ鐞嗗憳韬唤杩愯
  final String? executionWindow;     // 鎵ц绐楀彛
  final String? repeatInterval;      // 閲嶅闂撮殧
  final String? stopAfterDuration;   // 鎵ц瓒呮椂鏃堕棿

  TaskSchedule({
    required this.type,
    this.days = const [],
    required this.time,
    this.monthDay = 1,
    this.runAsAdministrator = false,
    this.executionWindow,
    this.repeatInterval,
    this.stopAfterDuration,
  });
}

/// 浠诲姟鎵ц鐘舵€佹灇涓?enum TaskExecutionStatus {
  pending,    // 绛夊緟鎵ц
  running,    // 姝ｅ湪鎵ц
  completed,  // 鎵ц瀹屾垚
  failed,     // 鎵ц澶辫触
  canceled,   // 宸插彇娑?  skipped,    // 宸茶烦杩?}

/// 浠诲姟鎵ц缁撴灉妯″瀷
class TaskExecutionResult {
  final String id;                   // 鎵ц璁板綍ID
  final String taskId;               // 浠诲姟ID
  final DateTime startTime;          // 寮€濮嬫椂闂?  final DateTime? endTime;           // 缁撴潫鏃堕棿
  final TaskExecutionStatus status;  // 鎵ц鐘舵€?  final String? resultMessage;       // 缁撴灉娑堟伅
  final int? exitCode;               // 閫€鍑虹爜
  final String? logPath;             // 鏃ュ織璺緞
  final Map<String, dynamic>? metrics; // 鎵ц鎸囨爣

  TaskExecutionResult({
    required this.id,
    required this.taskId,
    required this.startTime,
    this.endTime,
    required this.status,
    this.resultMessage,
    this.exitCode,
    this.logPath,
    this.metrics,
  });
}

/// 浠诲姟渚濊禆妯″瀷
class TaskDependency {
  final String taskId;               // 渚濊禆浠诲姟ID
  final bool waitForCompletion;      // 鏄惁绛夊緟渚濊禆浠诲姟瀹屾垚
  final bool continueOnFailure;      // 渚濊禆浠诲姟澶辫触鏃舵槸鍚︾户缁墽琛?
  TaskDependency({
    required this.taskId,
    this.waitForCompletion = true,
    this.continueOnFailure = false,
  });
}

/// 浠诲姟瑙﹀彂鏉′欢妯″瀷
class TaskTrigger {
  final String type;                 // 瑙﹀彂绫诲瀷
  final Map<String, dynamic> parameters; // 瑙﹀彂鍙傛暟

  TaskTrigger({
    required this.type,
    required this.parameters,
  });
}

/// 璁″垝浠诲姟妯″瀷
class ScheduledTask {
  final String id;                   // 浠诲姟ID
  final String name;                 // 浠诲姟鍚嶇О
  final String description;          // 浠诲姟描述
  final bool enabled;                // 鏄惁鍚敤
  final TaskSchedule schedule;       // 璋冨害淇℃伅
  final List<TaskTrigger> triggers;  // 瑙﹀彂鏉′欢
  final List<TaskDependency> dependencies; // 浠诲姟渚濊禆
  final String action;               // 鎵ц鍔ㄤ綔
  final String? arguments;           // 鎵ц鍙傛暟
  final String? workingDirectory;    // 宸ヤ綔鐩綍
  final String? userAccount;         // 鎵ц璐︽埛
  final bool hidden;                 // 鏄惁闅愯棌鎵ц
  final List<String> tags;           // 浠诲姟鏍囩
  final DateTime createdAt;          // 鍒涘缓鏃堕棿
  final DateTime updatedAt;          // 鏇存柊鏃堕棿
  final TaskExecutionResult? lastExecutionResult; // 涓婃鎵ц缁撴灉

  ScheduledTask({
    required this.id,
    required this.name,
    required this.description,
    required this.enabled,
    required this.schedule,
    this.triggers = const [],
    this.dependencies = const [],
    required this.action,
    this.arguments,
    this.workingDirectory,
    this.userAccount,
    this.hidden = false,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.lastExecutionResult,
  });
}

/// 浠诲姟鎵ц鏃ュ織妯″瀷
class TaskExecutionLog {
  final String id;                   // 鏃ュ織ID
  final String taskId;               // 浠诲姟ID
  final String executionId;          // 鎵ц璁板綍ID
  final DateTime timestamp;          // 鏃ュ織鏃堕棿
  final String level;                // 鏃ュ織绾у埆
  final String message;              // 鏃ュ織娑堟伅
  final String? details;             // 璇︾粏淇℃伅

  TaskExecutionLog({
    required this.id,
    required this.taskId,
    required this.executionId,
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });
}

/// 浠诲姟鍒嗙被妯″瀷
class TaskCategory {
  final String id;                   // 鍒嗙被ID
  final String name;                 // 鍒嗙被鍚嶇О
  final String description;          // 鍒嗙被描述
  final String icon;                 // 鍒嗙被鍥炬爣
  final int taskCount;               // 鍒嗙被涓嬩换鍔℃暟閲?
  TaskCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.taskCount = 0,
  });
}

/// 浠诲姟浼樺厛绾ф灇涓?enum TaskPriority {
  low,       // 浣庝紭鍏堢骇
  normal,    // 姝ｅ父浼樺厛绾?  high,      // 楂樹紭鍏堢骇
  critical,  // 鍏抽敭浼樺厛绾?}

/// 浠诲姟鎵ц涓婁笅鏂囨ā鍨?class TaskExecutionContext {
  final String executionId;          // 鎵цID
  final String taskId;               // 浠诲姟ID
  final DateTime startTime;          // 寮€濮嬫椂闂?  final Map<String, dynamic> environment; // 鐜鍙橀噺
  final Map<String, dynamic> parameters; // 鎵ц鍙傛暟
  final String workingDirectory;    // 宸ヤ綔鐩綍

  TaskExecutionContext({
    required this.executionId,
    required this.taskId,
    required this.startTime,
    this.environment = const {},
    this.parameters = const {},
    required this.workingDirectory,
  });
}



