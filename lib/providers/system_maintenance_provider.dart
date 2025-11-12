import 'package:flutter/material.dart';
import '../models/app_config.dart';

/// 缂佸瓨濮㈡禒璇插缁鐎烽弸姘
enum MaintenanceTaskType {
  /// 缁崵绮烘枃浠舵娴?  systemFileCheck,

  /// 绾句胶娲忕喊搴ｅ閺佸鎮?  diskDefragmentation,

  /// 缁崵绮烘枃浠舵竻鐞?  systemFileCleanup,

  /// 缁崵绮洪張宥呭娴兼ê瀵?  serviceOptimization,

  /// 濞夈劌鍞界悰銊︾閻?  registryCleanup,

  /// 閸氼垰濮╂い閫涚喘閸?  startupOptimization,

  /// 缁崵绮虹紓鎾崇摠娓呯悊
  systemCacheCleanup,

  /// 閹埖鍓版潪顖欐閹殿偅寮?  malwareScan,
}

/// 缂佸瓨濮㈡禒璇插閻樿埖鈧焦鐏囨稉?enum MaintenanceTaskStatus {
  /// 缁涘绶熸稉?  pending,

  /// 鏉╂稖顢戞稉?  inProgress,

  /// 瀹告彃鐣幋?  completed,

  /// 瀹告彃銇戠拹?  failed,

  /// 瀹歌尪鐑︽潻?  skipped,
}

/// 缂佸瓨濮㈡禒璇插缂佹挻鐏夌猾?class MaintenanceTaskResult {
  /// 娴犺濮熺猾璇茬€?  final MaintenanceTaskType type;

  /// 娴犺濮熼悩鑸碘偓?  final MaintenanceTaskStatus status;

  /// 娴犺濮熻繘搴?  final int progress;

  /// 娓呯悊婢堆冪毈(鐎涙濡?
  final int cleanedSize;

  /// 闁挎瑨顕ゆ穱鈩冧紖
  final String? errorMessage;

  /// 閼版妞?濮ｎ偆顫?
  final int durationMs;

  /// 閺嬪嫰鈧姴鍤遍弫?  const MaintenanceTaskResult({
    required this.type,
    this.status = MaintenanceTaskStatus.pending,
    this.progress = 0,
    this.cleanedSize = 0,
    this.errorMessage,
    this.durationMs = 0,
  });

  /// 閸掓稑缂撴稉鈧稉顏呮煀閻ㄥ嚜aintenanceTaskResult鐎圭偘绶ラ敍灞筋槻閸掑墎骞囬張澶婄杽娓氬娈戠仦鐐粹偓褍鑻熼弴瀛樻煀閹稿洤鐣剧殑灞炴€? MaintenanceTaskResult copyWith({
    MaintenanceTaskType? type,
    MaintenanceTaskStatus? status,
    int? progress,
    int? cleanedSize,
    String? errorMessage,
    int? durationMs,
  }) {
    return MaintenanceTaskResult(
      type: type ?? this.type,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      cleanedSize: cleanedSize ?? this.cleanedSize,
      errorMessage: errorMessage ?? this.errorMessage,
      durationMs: durationMs ?? this.durationMs,
    );
  }
}

/// 缁崵绮虹紒瀛樺Б閹绘劒绶甸懓鍛Ц閹胶琚?class SystemMaintenanceState {
  /// 鏄惁濮濓絽婀幍褑顢戠紒瀛樺Б
  final bool isRunning;

  /// 瑜版挸澧犲锝呮躬閹笛嗩攽閻ㄥ嫪鎹㈤崝?  final MaintenanceTaskType? currentTask;

  /// 娴犺濮熺紒鎾寸亯閸掓銆?  final List<MaintenanceTaskResult> taskResults;

  /// 閺佺繝缍嬭繘搴?  final int overallProgress;

  /// 鏄惁鍚敤閼奉亜濮╃紒瀛樺Б
  final bool autoMaintenanceEnabled;

  /// 閼奉亜濮╃紒瀛樺Б妫版垹宸?  final CleanupTaskFrequency maintenanceFrequency;

  /// 閺堚偓閸氬海娣幎銈嗘闂?  final DateTime? lastMaintenanceTime;

  /// 缁鳖垵顓告竻鐞嗘径褍鐨?鐎涙濡?
  final int totalCleanedSize;

  /// 閺嬪嫰鈧姴鍤遍弫?  const SystemMaintenanceState({
    this.isRunning = false,
    this.currentTask = null,
    this.taskResults = const [],
    this.overallProgress = 0,
    this.autoMaintenanceEnabled = false,
    this.maintenanceFrequency = CleanupTaskFrequency.weekly,
    this.lastMaintenanceTime = null,
    this.totalCleanedSize = 0,
  });

  /// 閸掓稑缂撴稉鈧稉顏呮煀閻ㄥ嚪ystemMaintenanceState鐎圭偘绶ラ敍灞筋槻閸掑墎骞囬張澶婄杽娓氬娈戠仦鐐粹偓褍鑻熼弴瀛樻煀閹稿洤鐣剧殑灞炴€? SystemMaintenanceState copyWith({
    bool? isRunning,
    MaintenanceTaskType? currentTask,
    List<MaintenanceTaskResult>? taskResults,
    int? overallProgress,
    bool? autoMaintenanceEnabled,
    CleanupTaskFrequency? maintenanceFrequency,
    DateTime? lastMaintenanceTime,
    int? totalCleanedSize,
  }) {
    return SystemMaintenanceState(
      isRunning: isRunning ?? this.isRunning,
      currentTask: currentTask ?? this.currentTask,
      taskResults: taskResults ?? this.taskResults,
      overallProgress: overallProgress ?? this.overallProgress,
      autoMaintenanceEnabled:
          autoMaintenanceEnabled ?? this.autoMaintenanceEnabled,
      maintenanceFrequency: maintenanceFrequency ?? this.maintenanceFrequency,
      lastMaintenanceTime: lastMaintenanceTime ?? this.lastMaintenanceTime,
      totalCleanedSize: totalCleanedSize ?? this.totalCleanedSize,
    );
  }
}

/// 缁崵绮虹紒瀛樺Б閹绘劒绶甸懓鍛閿涘矁绀嬬拹锝囶吀閻炲棛閮寸紒鐔烘樊閹躲倗娴夐崗宕囨畱閻樿埖鈧礁鎷伴幙宥勭稊
class SystemMaintenanceProvider extends ChangeNotifier {
  /// 瑜版挸澧犻悩鑸碘偓?  SystemMaintenanceState state = const SystemMaintenanceState(
    autoMaintenanceEnabled: false,
    maintenanceFrequency: CleanupTaskFrequency.weekly,
    lastMaintenanceTime: null,
  );

  /// 閺嬪嫰鈧姴鍤遍弫?  SystemMaintenanceProvider() {
    _initTaskResults();
  }

  /// 闁氨鐓￠幍鈧張澶屾磧閸氼剙娅掗敍鍫滃▏閻⑩€揾angeNotifier閻ㄥ埖otifyListeners閺傝纭堕敍?
  /// 閸掓繂顫愰崠鏍︽崲閸旓紕绮ㄩ弸婊冨灙鐞?  void _initTaskResults() {
    final tasks = getAllMaintenanceTasks();
    final initialResults =
        tasks.map((task) => MaintenanceTaskResult(type: task)).toList();
    _updateState(state.copyWith(taskResults: initialResults));
  }

  /// 閺囧瓨鏌婇悩鑸碘偓浣歌嫙闁氨鐓￠惄鎴濇儔閸?  void _updateState(SystemMaintenanceState newState) {
    state = newState;
    notifyListeners();
  }

  /// 閺囧瓨鏌婇懛顏勫З缂佸瓨濮㈤柊宥囩枂
  void updateAutoMaintenanceConfig({
    required bool enabled,
    required CleanupTaskFrequency frequency,
  }) {
    _updateState(state.copyWith(
      autoMaintenanceEnabled: enabled,
      maintenanceFrequency: frequency,
    ));
  }

  /// 瀵偓婵閮寸紒鐔烘樊閹?  Future<void> startMaintenance(List<MaintenanceTaskType> tasks) async {
    if (state.isRunning) return;

    // 閸掓繂顫愰崠鏍︽崲閸旓紕绮ㄩ弸?    final List<MaintenanceTaskResult> initialResults =
        tasks.map((task) => MaintenanceTaskResult(type: task)).toList();

    // 閺囧瓨鏌婇悩鑸碘偓浣疯礋鏉╂劘顢戞稉?    _updateState(state.copyWith(
      isRunning: true,
      taskResults: initialResults,
      overallProgress: 0,
      totalCleanedSize: 0,
    ));

    try {
      // 濡剝瀚欓幍褑顢戝В蹇庨嚋娴犺濮?      for (int i = 0; i < tasks.length; i++) {
        final task = tasks[i];
        _updateCurrentTask(task);

        // 濡剝瀚欐禒璇插杩涘害
        for (int progress = 0; progress <= 100; progress += 20) {
          _updateTaskProgress(task, progress);
          // 濡剝瀚欐禒璇插閹笛嗩攽閺冨爼妫?          await Future.delayed(const Duration(milliseconds: 100));
        }

        // 閺嶅洩顔囨禒璇插鐎瑰本鍨?        _completeTask(task, cleanedSize: 1024 * 1024 * (i + 1)); // 濡剝瀚欐竻鐞嗘径褍鐨?
        // 閺囧瓨鏌婇弫缈犵秼杩涘害
        final newOverallProgress = ((i + 1) / tasks.length * 100).round();
        _updateState(state.copyWith(overallProgress: newOverallProgress));
      }

      // 閺嶅洩顔囩紒瀛樺Б鐎瑰本鍨?      _updateState(state.copyWith(
        isRunning: false,
        currentTask: null,
        lastMaintenanceTime: DateTime.now(),
      ));
    } catch (error) {
      // 婢跺嫮鎮婇柨娆掝嚖
      if (state.currentTask != null) {
        _failTask(state.currentTask!, errorMessage: error.toString());
      }
      _updateState(state.copyWith(
        isRunning: false,
        currentTask: null,
      ));
    }
  }

  /// 鍙栨秷缂佸瓨濮?  void cancelMaintenance() {
    if (state.currentTask != null) {
      _skipTask(state.currentTask!);
    }
    _updateState(state.copyWith(
      isRunning: false,
      currentTask: null,
    ));
  }

  /// 閺囧瓨鏌婅ぐ鎾冲娴犺濮?  void _updateCurrentTask(MaintenanceTaskType task) {
    _updateState(state.copyWith(currentTask: task));
  }

  /// 閺囧瓨鏌婃禒璇插杩涘害
  void _updateTaskProgress(MaintenanceTaskType task, int progress) {
    final updatedResults = state.taskResults.map((result) {
      if (result.type == task) {
        return result.copyWith(
          progress: progress,
          status: progress == 0
              ? MaintenanceTaskStatus.pending
              : MaintenanceTaskStatus.inProgress,
        );
      }
      return result;
    }).toList();

    _updateState(state.copyWith(taskResults: updatedResults));
  }

  /// 鐎瑰本鍨氭禒璇插
  void _completeTask(MaintenanceTaskType task, {required int cleanedSize}) {
    final updatedResults = state.taskResults.map((result) {
      if (result.type == task) {
        return result.copyWith(
          status: MaintenanceTaskStatus.completed,
          progress: 100,
          cleanedSize: cleanedSize,
        );
      }
      return result;
    }).toList();

    // 鐠侊紕鐣婚幀缁樼閻炲棗銇囩亸?    final totalCleanedSize =
        updatedResults.fold<int>(0, (sum, result) => sum + result.cleanedSize);

    _updateState(state.copyWith(
      taskResults: updatedResults,
      totalCleanedSize: totalCleanedSize,
    ));
  }

  /// 娴犺濮熼敊璇?  void _failTask(MaintenanceTaskType task, {required String errorMessage}) {
    final updatedResults = state.taskResults.map((result) {
      if (result.type == task) {
        return result.copyWith(
          status: MaintenanceTaskStatus.failed,
          errorMessage: errorMessage,
        );
      }
      return result;
    }).toList();

    _updateState(state.copyWith(taskResults: updatedResults));
  }

  /// 鐠哄疇绻冩禒璇插
  void _skipTask(MaintenanceTaskType task) {
    final updatedResults = state.taskResults.map((result) {
      if (result.type == task) {
        return result.copyWith(
          status: MaintenanceTaskStatus.skipped,
        );
      }
      return result;
    }).toList();

    _updateState(state.copyWith(taskResults: updatedResults));
  }

  /// 闁插秶鐤嗙紒瀛樺Б閻樿埖鈧?  void resetMaintenanceState() {
    _updateState(const SystemMaintenanceState(
      autoMaintenanceEnabled: false,
      maintenanceFrequency: CleanupTaskFrequency.weekly,
      lastMaintenanceTime: null,
    ));
  }

  /// 妫€娴嬨儲妲搁崥锕傛付鐟曚焦澧界悰宀冨殰閸斻劎娣幎?  bool shouldRunAutoMaintenance() {
    if (!state.autoMaintenanceEnabled || state.lastMaintenanceTime == null) {
      return false;
    }

    final now = DateTime.now();
    final lastMaintenance = state.lastMaintenanceTime!;
    final difference = now.difference(lastMaintenance);

    switch (state.maintenanceFrequency) {
      case CleanupTaskFrequency.daily:
        return difference.inDays >= 1;
      case CleanupTaskFrequency.weekly:
        return difference.inDays >= 7;
      case CleanupTaskFrequency.monthly:
        return difference.inDays >= 30;
      case CleanupTaskFrequency.never:
      default:
        return false;
    }
  }

  /// 閼惧嘲褰囨禒璇插閻ㄥ嫭妯夌粈鍝勬倳缁?  String getTaskDisplayName(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemFileCheck:
        return '缁崵绮烘枃浠舵娴?;
      case MaintenanceTaskType.diskDefragmentation:
        return '绾句胶娲忕喊搴ｅ閺佸鎮?;
      case MaintenanceTaskType.systemFileCleanup:
        return '缁崵绮烘枃浠舵竻鐞?;
      case MaintenanceTaskType.serviceOptimization:
        return '缁崵绮洪張宥呭娴兼ê瀵?;
      case MaintenanceTaskType.registryCleanup:
        return '濞夈劌鍞界悰銊︾閻?;
      case MaintenanceTaskType.startupOptimization:
        return '閸氼垰濮╂い閫涚喘閸?;
      case MaintenanceTaskType.systemCacheCleanup:
        return '缁崵绮虹紓鎾崇摠娓呯悊';
      case MaintenanceTaskType.malwareScan:
        return '閹埖鍓版潪顖欐閹殿偅寮?;
      default:
        return '閺堫亞鐓℃禒璇插';
    }
  }

  /// 閼惧嘲褰囨禒璇插閻ㄥ嫬娴橀弽?  IconData getTaskIcon(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemFileCheck:
        return Icons.system_update;
      case MaintenanceTaskType.diskDefragmentation:
        return Icons.storage;
      case MaintenanceTaskType.systemFileCleanup:
        return Icons.cleaning_services;
      case MaintenanceTaskType.serviceOptimization:
        return Icons.tune;
      case MaintenanceTaskType.registryCleanup:
        return Icons.settings_system_daydream;
      case MaintenanceTaskType.startupOptimization:
        return Icons.start;
      case MaintenanceTaskType.systemCacheCleanup:
        return Icons.cloud_off;
      case MaintenanceTaskType.malwareScan:
        return Icons.security;
      default:
        return Icons.help;
    }
  }

  /// 閼惧嘲褰囬幍鈧張澶婂讲閻劎娈戠紒瀛樺Б娴犺濮?  List<MaintenanceTaskType> getAllMaintenanceTasks() {
    return [
      MaintenanceTaskType.systemFileCheck,
      MaintenanceTaskType.diskDefragmentation,
      MaintenanceTaskType.systemFileCleanup,
      MaintenanceTaskType.serviceOptimization,
      MaintenanceTaskType.registryCleanup,
      MaintenanceTaskType.startupOptimization,
      MaintenanceTaskType.systemCacheCleanup,
      MaintenanceTaskType.malwareScan,
    ];
  }

  /// 閼惧嘲褰囨禒璇插閻樿埖鈧胶娈戦弰鍓с仛閺傚洦婀?  String getTaskStatusText(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return '缁涘绶熸稉?;
      case MaintenanceTaskStatus.inProgress:
        return '鏉╂稖顢戞稉?;
      case MaintenanceTaskStatus.completed:
        return '瀹告彃鐣幋?;
      case MaintenanceTaskStatus.failed:
        return '瀹告彃銇戠拹?;
      case MaintenanceTaskStatus.skipped:
        return '瀹歌尪鐑︽潻?;
      default:
        return '閺堫亞鐓￠悩鑸碘偓?;
    }
  }

  /// 閼惧嘲褰囨禒璇插閻樿埖鈧胶娈戞０婊嗗
  Color getTaskStatusColor(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return Colors.grey;
      case MaintenanceTaskStatus.inProgress:
        return Colors.blue;
      case MaintenanceTaskStatus.completed:
        return Colors.green;
      case MaintenanceTaskStatus.failed:
        return Colors.red;
      case MaintenanceTaskStatus.skipped:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

