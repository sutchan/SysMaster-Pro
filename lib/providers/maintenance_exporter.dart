import 'system_maintenance_provider.dart';

/// 鐎电厧鍤化鑽ょ埠缂佸瓨濮㈢紒鎾寸亯閸掔増鏋冩禒?class MaintenanceExporter {
  /// 鐎电厧鍤紒瀛樺Б缂佹挻鐏夐崚鐧圫V閺嶇厧绱?  static String exportToCsv(SystemMaintenanceState state) {
    final StringBuffer buffer = StringBuffer();

    // 鍐欏叆CSV婢舵挳鍎?    buffer.writeln('娴犺濮熼崥宥囆?閻樿埖鈧?杩涘害,娓呯悊婢堆冪毈(MB),闁挎瑨顕ゆ穱鈩冧紖');

    // 鍐欏叆娴犺濮熺紒鎾寸亯
    for (final result in state.taskResults) {
      final displayName = _getTaskDisplayName(result.type);
      final statusText = _getTaskStatusText(result.status);
      final cleanedSizeMB = (result.cleanedSize / (1024 * 1024)).toStringAsFixed(2);
      final errorMessage = result.errorMessage ?? '';

      // 鏉烆兛绠烠SV閻楄鐣╃€涙顑?      final escapedDisplayName = _escapeCsvField(displayName);
      final escapedErrorMessage = _escapeCsvField(errorMessage);

      buffer.writeln('$escapedDisplayName,$statusText,${result.progress},$cleanedSizeMB,$escapedErrorMessage');
    }

    return buffer.toString();
  }

  /// 閼惧嘲褰囨禒璇插閻ㄥ嫭妯夌粈鍝勬倳缁?  static String _getTaskDisplayName(MaintenanceTaskType type) {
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

  /// 閼惧嘲褰囨禒璇插閻樿埖鈧胶娈戦弰鍓с仛閺傚洦婀?  static String _getTaskStatusText(MaintenanceTaskStatus status) {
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

  /// 鏉烆兛绠烠SV鐎涙顔屾稉顓犳畱閻楄鐣╃€涙顑?  static String _escapeCsvField(String field) {
    if (field.contains(',') || field.contains('"') || field.contains('\n')) {
      // 閺囨寧宕查崣灞界穿閸欒渹璐熸稉銈勯嚋閸欏苯绱╅崣?      final escaped = field.replaceAll('"', '""');
      // 閻劌寮诲鏇炲娇閸栧懎娲跨€涙顔?      return '"$escaped"';
    }
    return field;
  }
}
