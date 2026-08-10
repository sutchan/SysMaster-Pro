// lib/l10n/app_localizations.dart v1.5.2
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('zh', 'CN'),
    Locale('zh', 'TW'),
    Locale('es', 'ES'),
    Locale('fr', 'FR'),
    Locale('de', 'DE'),
    Locale('ja', 'JP'),
    Locale('ko', 'KR'),
    Locale('pt', 'BR'),
    Locale('ru', 'RU'),
    Locale('ar', 'SA'),
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': _enStrings,
    'zh': _zhStrings,
    'zh_TW': _zhTWStrings,
    'es': _esStrings,
    'fr': _frStrings,
    'de': _deStrings,
    'ja': _jaStrings,
    'ko': _koStrings,
    'pt_BR': _ptBRStrings,
    'ru': _ruStrings,
    'ar': _arStrings,
  };

  String _getString(String key) {
    final langCode = locale.languageCode;
    final countryCode = locale.countryCode ?? '';
    final keyWithCountry = '${langCode}_$countryCode';

    if (_localizedValues.containsKey(keyWithCountry)) {
      return _localizedValues[keyWithCountry]![key] ?? key;
    }
    return _localizedValues['en']![key] ?? key;
  }

  String get appName => _getString('appName');
  String get dashboard => _getString('dashboard');
  String get performanceMonitor => _getString('performanceMonitor');
  String get memoryOptimizer => _getString('memoryOptimizer');
  String get diskManagement => _getString('diskManagement');
  String get processManager => _getString('processManager');
  String get networkMonitor => _getString('networkMonitor');
  String get startupManager => _getString('startupManager');
  String get systemOptimization => _getString('systemOptimization');
  String get performanceOptimizer => _getString('performanceOptimizer');
  String get cleanupHistory => _getString('cleanupHistory');
  String get cDriveCleaner => _getString('cDriveCleaner');
  String get logViewer => _getString('logViewer');
  String get settings => _getString('settings');
  String get about => _getString('about');
  String get systemInfo => _getString('systemInfo');
  String get systemCleanup => _getString('systemCleanup');
  String get maintenanceTask => _getString('maintenanceTask');
  String get maintenanceResult => _getString('maintenanceResult');

  String get cpu => _getString('cpu');
  String get memory => _getString('memory');
  String get disk => _getString('disk');
  String get network => _getString('network');
  String get gpu => _getString('gpu');
  String get used => _getString('used');
  String get free => _getString('free');
  String get total => _getString('total');

  String get start => _getString('start');
  String get stop => _getString('stop');
  String get restart => _getString('restart');
  String get save => _getString('save');
  String get cancel => _getString('cancel');
  String get delete => _getString('delete');
  String get edit => _getString('edit');
  String get add => _getString('add');
  String get refresh => _getString('refresh');
  String get export => _getString('export');
  String get import => _getString('import');

  String get scan => _getString('scan');
  String get clean => _getString('clean');
  String get optimize => _getString('optimize');
  String get analyze => _getString('analyze');

  String get success => _getString('success');
  String get error => _getString('error');
  String get warning => _getString('warning');
  String get info => _getString('info');
  String get loading => _getString('loading');
  String get noData => _getString('noData');

  String get themeMode => _getString('themeMode');
  String get language => _getString('language');
  String get autoStart => _getString('autoStart');
  String get notifications => _getString('notifications');

  String get systemOverview => _getString('systemOverview');
  String get performanceMetrics => _getString('performanceMetrics');
  String get recentActivity => _getString('recentActivity');
  String get quickActions => _getString('quickActions');

  String get oneClickOptimize => _getString('oneClickOptimize');
  String get viewDetails => _getString('viewDetails');
  String get systemHealth => _getString('systemHealth');
  String get temperature => _getString('temperature');
  String get optimizationSuggestions => _getString('optimizationSuggestions');
  String get memoryOptimizationTip => _getString('memoryOptimizationTip');
  String get connections => _getString('connections');

  // 进程管理模块文案（v1.5.2）
  String get processManagerTitle => _getString('processManagerTitle');
  String get searchProcess => _getString('searchProcess');
  String get colName => _getString('colName');
  String get colPid => _getString('colPid');
  String get colCpu => _getString('colCpu');
  String get colMemory => _getString('colMemory');
  String get colPriority => _getString('colPriority');
  String get colStatus => _getString('colStatus');
  String get totalProcesses => _getString('totalProcesses');
  String get runningProcesses => _getString('runningProcesses');
  String get totalCpuUsage => _getString('totalCpuUsage');
  String get totalMemory => _getString('totalMemory');
  String get noProcessFound => _getString('noProcessFound');
  String get loadFailed => _getString('loadFailed');
  String get setPriority => _getString('setPriority');
  String get suspend => _getString('suspend');
  String get resume => _getString('resume');
  String get terminate => _getString('terminate');
  String get priorityUpdated => _getString('priorityUpdated');
  String get processSuspended => _getString('processSuspended');
  String get processResumed => _getString('processResumed');
  String get processTerminated => _getString('processTerminated');
  String get operationFailed => _getString('operationFailed');
  String get terminateConfirm => _getString('terminateConfirm');
  String get statusRunning => _getString('statusRunning');
  String get statusSuspended => _getString('statusSuspended');
  String get statusNotResponding => _getString('statusNotResponding');
  String get statusTerminated => _getString('statusTerminated');
  String get priorityIdle => _getString('priorityIdle');
  String get priorityBelowNormal => _getString('priorityBelowNormal');
  String get priorityNormal => _getString('priorityNormal');
  String get priorityAboveNormal => _getString('priorityAboveNormal');
  String get priorityHigh => _getString('priorityHigh');
  String get priorityRealTime => _getString('priorityRealTime');
  String get pathLabel => _getString('pathLabel');
  String get usernameLabel => _getString('usernameLabel');
  String get descriptionLabel => _getString('descriptionLabel');
  String get startTimeLabel => _getString('startTimeLabel');
  String get close => _getString('close');
  String get confirm => _getString('confirm');

  static const Map<String, String> _enStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': 'Dashboard',
    'performanceMonitor': 'Performance Monitor',
    'memoryOptimizer': 'Memory Optimizer',
    'diskManagement': 'Disk Management',
    'processManager': 'Process Manager',
    'networkMonitor': 'Network Monitor',
    'startupManager': 'Startup Manager',
    'systemOptimization': 'System Optimization',
    'performanceOptimizer': 'Performance Optimizer',
    'cleanupHistory': 'Cleanup History',
    'cDriveCleaner': 'C Drive Cleaner',
    'logViewer': 'Log Viewer',
    'settings': 'Settings',
    'about': 'About',
    'systemInfo': 'System Info',
    'systemCleanup': 'System Cleanup',
    'maintenanceTask': 'Maintenance Task',
    'maintenanceResult': 'Maintenance Result',
    'cpu': 'CPU',
    'memory': 'Memory',
    'disk': 'Disk',
    'network': 'Network',
    'gpu': 'GPU',
    'used': 'Used',
    'free': 'Free',
    'total': 'Total',
    'start': 'Start',
    'stop': 'Stop',
    'restart': 'Restart',
    'save': 'Save',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'edit': 'Edit',
    'add': 'Add',
    'refresh': 'Refresh',
    'export': 'Export',
    'import': 'Import',
    'scan': 'Scan',
    'clean': 'Clean',
    'optimize': 'Optimize',
    'analyze': 'Analyze',
    'success': 'Success',
    'error': 'Error',
    'warning': 'Warning',
    'info': 'Info',
    'loading': 'Loading...',
    'noData': 'No Data',
    'themeMode': 'Theme Mode',
    'language': 'Language',
    'autoStart': 'Auto Start',
    'notifications': 'Notifications',
    'systemOverview': 'System Overview',
    'performanceMetrics': 'Performance Metrics',
    'recentActivity': 'Recent Activity',
    'quickActions': 'Quick Actions',
    'oneClickOptimize': 'One-Click Optimize',
    'viewDetails': 'View Details',
    'systemHealth': 'System Health',
    'temperature': 'Temp',
    'optimizationSuggestions': 'Optimization Suggestions',
    'memoryOptimizationTip':
        'Close unused applications and clear browser caches to free memory.',
    'connections': 'Connections',
    'processManagerTitle': 'Process Manager',
    'searchProcess': 'Search process name / user / description',
    'colName': 'Name',
    'colPid': 'PID',
    'colCpu': 'CPU',
    'colMemory': 'Memory',
    'colPriority': 'Priority',
    'colStatus': 'Status',
    'totalProcesses': 'Total',
    'runningProcesses': 'Running',
    'totalCpuUsage': 'Total CPU',
    'totalMemory': 'Total Memory',
    'noProcessFound': 'No process found',
    'loadFailed': 'Failed to load',
    'setPriority': 'Set Priority',
    'suspend': 'Suspend',
    'resume': 'Resume',
    'terminate': 'Terminate',
    'priorityUpdated': 'Priority updated',
    'processSuspended': 'Process suspended',
    'processResumed': 'Process resumed',
    'processTerminated': 'Process terminated',
    'operationFailed': 'Operation failed',
    'terminateConfirm': 'Terminate process',
    'statusRunning': 'Running',
    'statusSuspended': 'Suspended',
    'statusNotResponding': 'Not Responding',
    'statusTerminated': 'Terminated',
    'priorityIdle': 'Idle',
    'priorityBelowNormal': 'Below Normal',
    'priorityNormal': 'Normal',
    'priorityAboveNormal': 'Above Normal',
    'priorityHigh': 'High',
    'priorityRealTime': 'Real Time',
    'pathLabel': 'Path',
    'usernameLabel': 'User',
    'descriptionLabel': 'Description',
    'startTimeLabel': 'Start Time',
    'close': 'Close',
    'confirm': 'OK',
  };

  static const Map<String, String> _zhStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': '仪表盘',
    'performanceMonitor': '性能监控',
    'memoryOptimizer': '内存优化',
    'diskManagement': '磁盘管理',
    'processManager': '进程管理',
    'networkMonitor': '网络监控',
    'startupManager': '启动管理',
    'systemOptimization': '系统优化',
    'performanceOptimizer': '性能优化',
    'cleanupHistory': '清理历史',
    'cDriveCleaner': 'C盘清理',
    'logViewer': '日志查看',
    'settings': '设置',
    'about': '关于',
    'systemInfo': '系统信息',
    'systemCleanup': '系统清理',
    'maintenanceTask': '维护任务',
    'maintenanceResult': '维护结果',
    'cpu': 'CPU',
    'memory': '内存',
    'disk': '磁盘',
    'network': '网络',
    'gpu': '显卡',
    'used': '已用',
    'free': '可用',
    'total': '总计',
    'start': '启动',
    'stop': '停止',
    'restart': '重启',
    'save': '保存',
    'cancel': '取消',
    'delete': '删除',
    'edit': '编辑',
    'add': '添加',
    'refresh': '刷新',
    'export': '导出',
    'import': '导入',
    'scan': '扫描',
    'clean': '清理',
    'optimize': '优化',
    'analyze': '分析',
    'success': '成功',
    'error': '错误',
    'warning': '警告',
    'info': '信息',
    'loading': '加载中...',
    'noData': '暂无数据',
    'themeMode': '主题模式',
    'language': '语言',
    'autoStart': '开机启动',
    'notifications': '通知',
    'systemOverview': '系统概览',
    'performanceMetrics': '性能指标',
    'recentActivity': '最近活动',
    'quickActions': '快捷操作',
    'oneClickOptimize': '一键优化',
    'viewDetails': '查看详情',
    'systemHealth': '系统健康',
    'temperature': '温度',
    'optimizationSuggestions': '优化建议',
    'memoryOptimizationTip': '关闭不使用的程序并清理浏览器缓存以释放内存。',
    'connections': '连接',
    'processManagerTitle': '进程管理',
    'searchProcess': '搜索进程名 / 用户 / 描述',
    'colName': '名称',
    'colPid': 'PID',
    'colCpu': 'CPU',
    'colMemory': '内存',
    'colPriority': '优先级',
    'colStatus': '状态',
    'totalProcesses': '总进程',
    'runningProcesses': '运行中',
    'totalCpuUsage': '总 CPU',
    'totalMemory': '总内存',
    'noProcessFound': '未找到进程',
    'loadFailed': '加载失败',
    'setPriority': '设置优先级',
    'suspend': '暂停',
    'resume': '恢复',
    'terminate': '终止进程',
    'priorityUpdated': '优先级已更新',
    'processSuspended': '进程已暂停',
    'processResumed': '进程已恢复',
    'processTerminated': '进程已终止',
    'operationFailed': '操作失败',
    'terminateConfirm': '确定要终止进程',
    'statusRunning': '运行中',
    'statusSuspended': '已暂停',
    'statusNotResponding': '无响应',
    'statusTerminated': '已结束',
    'priorityIdle': '空闲',
    'priorityBelowNormal': '低于标准',
    'priorityNormal': '标准',
    'priorityAboveNormal': '高于标准',
    'priorityHigh': '高',
    'priorityRealTime': '实时',
    'pathLabel': '路径',
    'usernameLabel': '用户',
    'descriptionLabel': '描述',
    'startTimeLabel': '启动时间',
    'close': '关闭',
    'confirm': '确定',
  };

  static const Map<String, String> _zhTWStrings = _zhStrings;
  static const Map<String, String> _esStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': 'Panel de Control',
    'performanceMonitor': 'Monitor de Rendimiento',
    'memoryOptimizer': 'Optimizador de Memoria',
    'diskManagement': 'Gestion de Disco',
    'processManager': 'Gestor de Procesos',
    'networkMonitor': 'Monitor de Red',
    'startupManager': 'Gestor de Inicio',
    'systemOptimization': 'Optimizacion del Sistema',
    'performanceOptimizer': 'Optimizador de Rendimiento',
    'cleanupHistory': 'Historial de Limpieza',
    'cDriveCleaner': 'Limpiador de Disco C',
    'logViewer': 'Visor de Registros',
    'settings': 'Configuracion',
    'about': 'Acerca de',
    'systemInfo': 'Info del Sistema',
    'systemCleanup': 'Limpieza del Sistema',
    'maintenanceTask': 'Tarea de Mantenimiento',
    'maintenanceResult': 'Resultado de Mantenimiento',
    'cpu': 'CPU',
    'memory': 'Memoria',
    'disk': 'Disco',
    'network': 'Red',
    'gpu': 'GPU',
    'start': 'Iniciar',
    'stop': 'Detener',
    'restart': 'Reiniciar',
    'save': 'Guardar',
    'cancel': 'Cancelar',
    'delete': 'Eliminar',
    'edit': 'Editar',
    'add': 'Agregar',
    'refresh': 'Actualizar',
    'export': 'Exportar',
    'import': 'Importar',
    'scan': 'Escanear',
    'clean': 'Limpiar',
    'optimize': 'Optimizar',
    'analyze': 'Analizar',
    'success': 'Exito',
    'error': 'Error',
    'warning': 'Advertencia',
    'info': 'Informacion',
    'loading': 'Cargando...',
    'noData': 'Sin Datos',
    'themeMode': 'Modo de Tema',
    'language': 'Idioma',
    'autoStart': 'Inicio Automatico',
    'notifications': 'Notificaciones',
    'systemOverview': 'Resumen del Sistema',
    'performanceMetrics': 'Metricas de Rendimiento',
    'recentActivity': 'Actividad Reciente',
    'quickActions': 'Acciones Rapidas',
    'oneClickOptimize': 'Optimizar con Un Clic',
    'viewDetails': 'Ver Detalles',
    'systemHealth': 'Salud del Sistema',
  };

  static const Map<String, String> _frStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': 'Tableau de Bord',
    'performanceMonitor': 'Moniteur de Performance',
    'memoryOptimizer': 'Optimiseur de Memoire',
    'diskManagement': 'Gestion des Disques',
    'processManager': 'Gestionnaire de Processus',
    'networkMonitor': 'Moniteur Reseau',
    'startupManager': 'Gestionnaire de Demarrage',
    'systemOptimization': 'Optimisation du Systeme',
    'performanceOptimizer': 'Optimiseur de Performance',
    'cleanupHistory': 'Historique de Nettoyage',
    'cDriveCleaner': 'Nettoyeur de Disque C',
    'logViewer': 'Visionneur de Journaux',
    'settings': 'Parametres',
    'about': 'A Propos',
    'systemInfo': 'Info Systeme',
    'systemCleanup': 'Nettoyage Systeme',
    'maintenanceTask': 'Tache de Maintenance',
    'maintenanceResult': 'Resultat de Maintenance',
    'cpu': 'CPU',
    'memory': 'Memoire',
    'disk': 'Disque',
    'network': 'Reseau',
    'gpu': 'GPU',
    'start': 'Demarrer',
    'stop': 'Arreter',
    'restart': 'Redemarrer',
    'save': 'Enregistrer',
    'cancel': 'Annuler',
    'delete': 'Supprimer',
    'edit': 'Modifier',
    'add': 'Ajouter',
    'refresh': 'Actualiser',
    'export': 'Exporter',
    'import': 'Importer',
    'scan': 'Scanner',
    'clean': 'Nettoyer',
    'optimize': 'Optimiser',
    'analyze': 'Analyser',
    'success': 'Succes',
    'error': 'Erreur',
    'warning': 'Avertissement',
    'info': 'Information',
    'loading': 'Chargement...',
    'noData': 'Aucune Donnee',
    'themeMode': 'Mode de Theme',
    'language': 'Langue',
    'autoStart': 'Demarrage Auto',
    'notifications': 'Notifications',
    'systemOverview': 'Apercu Systeme',
    'performanceMetrics': 'Metriques de Performance',
    'recentActivity': 'Activite Recente',
    'quickActions': 'Actions Rapides',
    'oneClickOptimize': 'Optimisation en Un Clic',
    'viewDetails': 'Voir les Details',
    'systemHealth': 'Sante du Systeme',
  };

  static const Map<String, String> _deStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': 'Dashboard',
    'performanceMonitor': 'Leistungsmonitor',
    'memoryOptimizer': 'Speicheroptimierer',
    'diskManagement': 'Festplattenverwaltung',
    'processManager': 'Prozessmanager',
    'networkMonitor': 'Netzwerkmonitor',
    'startupManager': 'Autostart-Manager',
    'systemOptimization': 'Systemoptimierung',
    'performanceOptimizer': 'Leistungsoptimierer',
    'cleanupHistory': 'Bereinigungsverlauf',
    'cDriveCleaner': 'Laufwerk C Bereiniger',
    'logViewer': 'Protokollanzeige',
    'settings': 'Einstellungen',
    'about': 'Uber',
    'systemInfo': 'Systeminfo',
    'systemCleanup': 'Systembereinigung',
    'maintenanceTask': 'Wartungsaufgabe',
    'maintenanceResult': 'Wartungsergebnis',
    'cpu': 'CPU',
    'memory': 'Speicher',
    'disk': 'Festplatte',
    'network': 'Netzwerk',
    'gpu': 'GPU',
    'start': 'Starten',
    'stop': 'Stoppen',
    'restart': 'Neustarten',
    'save': 'Speichern',
    'cancel': 'Abbrechen',
    'delete': 'Loschen',
    'edit': 'Bearbeiten',
    'add': 'Hinzufugen',
    'refresh': 'Aktualisieren',
    'export': 'Exportieren',
    'import': 'Importieren',
    'scan': 'Scannen',
    'clean': 'Bereinigen',
    'optimize': 'Optimieren',
    'analyze': 'Analysieren',
    'success': 'Erfolg',
    'error': 'Fehler',
    'warning': 'Warnung',
    'info': 'Info',
    'loading': 'Laden...',
    'noData': 'Keine Daten',
    'themeMode': 'Designmodus',
    'language': 'Sprache',
    'autoStart': 'Autostart',
    'notifications': 'Benachrichtigungen',
    'systemOverview': 'Systemubersicht',
    'performanceMetrics': 'Leistungsmetriken',
    'recentActivity': 'Letzte Aktivitat',
    'quickActions': 'Schnellaktionen',
    'oneClickOptimize': 'Einklick-Optimierung',
    'viewDetails': 'Details Anzeigen',
    'systemHealth': 'Systemzustand',
  };

  static const Map<String, String> _jaStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': 'ダッシュボード',
    'performanceMonitor': 'パフォーマンスモニター',
    'memoryOptimizer': 'メモリ最適化',
    'diskManagement': 'ディスク管理',
    'processManager': 'プロセスマネージャー',
    'networkMonitor': 'ネットワークモニター',
    'startupManager': 'スタートアップ管理',
    'systemOptimization': 'システム最適化',
    'performanceOptimizer': 'パフォーマンス最適化',
    'cleanupHistory': 'クリーンアップ履歴',
    'cDriveCleaner': 'Cドライブクリーナー',
    'logViewer': 'ログビューア',
    'settings': '設定',
    'about': 'について',
    'systemInfo': 'システム情報',
    'systemCleanup': 'システムクリーンアップ',
    'maintenanceTask': 'メンテナンスタスク',
    'maintenanceResult': 'メンテナンス結果',
    'cpu': 'CPU',
    'memory': 'メモリ',
    'disk': 'ディスク',
    'network': 'ネットワーク',
    'gpu': 'GPU',
    'start': '開始',
    'stop': '停止',
    'restart': '再起動',
    'save': '保存',
    'cancel': 'キャンセル',
    'delete': '削除',
    'edit': '編集',
    'add': '追加',
    'refresh': '更新',
    'export': 'エクスポート',
    'import': 'インポート',
    'scan': 'スキャン',
    'clean': 'クリーン',
    'optimize': '最適化',
    'analyze': '分析',
    'success': '成功',
    'error': 'エラー',
    'warning': '警告',
    'info': '情報',
    'loading': '読み込み中...',
    'noData': 'データなし',
    'themeMode': 'テーマモード',
    'language': '言語',
    'autoStart': '自動起動',
    'notifications': '通知',
    'systemOverview': 'システム概要',
    'performanceMetrics': 'パフォーマンス指標',
    'recentActivity': '最近のアクティビティ',
    'quickActions': 'クイックアクション',
    'oneClickOptimize': 'ワンスティック最適化',
    'viewDetails': '詳細を表示',
    'systemHealth': 'システム正常性',
  };

  static const Map<String, String> _koStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': '대시보드',
    'performanceMonitor': '성능 모니터',
    'memoryOptimizer': '메모리 최적화',
    'diskManagement': '디스크 관리',
    'processManager': '프로세스 관리자',
    'networkMonitor': '네트워크 모니터',
    'startupManager': '시작 프로그램 관리',
    'systemOptimization': '시스템 최적화',
    'performanceOptimizer': '성능 최적화',
    'cleanupHistory': '정리 기록',
    'cDriveCleaner': 'C 드라이브 클리너',
    'logViewer': '로그 뷰어',
    'settings': '설정',
    'about': '정보',
    'systemInfo': '시스템 정보',
    'systemCleanup': '시스템 정리',
    'maintenanceTask': '유지보수 작업',
    'maintenanceResult': '유지보수 결과',
    'cpu': 'CPU',
    'memory': '메모리',
    'disk': '디스크',
    'network': '네트워크',
    'gpu': 'GPU',
    'start': '시작',
    'stop': '중지',
    'restart': '다시 시작',
    'save': '저장',
    'cancel': '취소',
    'delete': '삭제',
    'edit': '편집',
    'add': '추가',
    'refresh': '새로 고침',
    'export': '내보내기',
    'import': '가져오기',
    'scan': '스캔',
    'clean': '정리',
    'optimize': '최적화',
    'analyze': '분석',
    'success': '성공',
    'error': '오류',
    'warning': '경고',
    'info': '정보',
    'loading': '로딩 중...',
    'noData': '데이터 없음',
    'themeMode': '테마 모드',
    'language': '언어',
    'autoStart': '자동 시작',
    'notifications': '알림',
    'systemOverview': '시스템 개요',
    'performanceMetrics': '성능 지표',
    'recentActivity': '최근 활동',
    'quickActions': '빠른 작업',
    'oneClickOptimize': '원클릭 최적화',
    'viewDetails': '세부 정보 보기',
    'systemHealth': '시스템 상태',
  };

  static const Map<String, String> _ptBRStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': 'Painel',
    'performanceMonitor': 'Monitor de Desempenho',
    'memoryOptimizer': 'Otimizador de Memoria',
    'diskManagement': 'Gerenciamento de Disco',
    'processManager': 'Gerenciador de Processos',
    'networkMonitor': 'Monitor de Rede',
    'startupManager': 'Gerenciador de Inicializacao',
    'systemOptimization': 'Otimizacao do Sistema',
    'performanceOptimizer': 'Otimizador de Desempenho',
    'cleanupHistory': 'Historico de Limpeza',
    'cDriveCleaner': 'Limpador de Disco C',
    'logViewer': 'Visualizador de Logs',
    'settings': 'Configuracoes',
    'about': 'Sobre',
    'systemInfo': 'Info do Sistema',
    'systemCleanup': 'Limpeza do Sistema',
    'maintenanceTask': 'Tarefa de Manutencao',
    'maintenanceResult': 'Resultado da Manutencao',
    'cpu': 'CPU',
    'memory': 'Memoria',
    'disk': 'Disco',
    'network': 'Rede',
    'gpu': 'GPU',
    'start': 'Iniciar',
    'stop': 'Parar',
    'restart': 'Reiniciar',
    'save': 'Salvar',
    'cancel': 'Cancelar',
    'delete': 'Excluir',
    'edit': 'Editar',
    'add': 'Adicionar',
    'refresh': 'Atualizar',
    'export': 'Exportar',
    'import': 'Importar',
    'scan': 'Escanear',
    'clean': 'Limpar',
    'optimize': 'Otimizar',
    'analyze': 'Analisar',
    'success': 'Sucesso',
    'error': 'Erro',
    'warning': 'Aviso',
    'info': 'Info',
    'loading': 'Carregando...',
    'noData': 'Sem Dados',
    'themeMode': 'Modo de Tema',
    'language': 'Idioma',
    'autoStart': 'Inicio Automatico',
    'notifications': 'Notificacoes',
    'systemOverview': 'Visao Geral do Sistema',
    'performanceMetrics': 'Metricas de Desempenho',
    'recentActivity': 'Atividade Recente',
    'quickActions': 'Acoes Rapidas',
    'oneClickOptimize': 'Otimizacao em Um Clique',
    'viewDetails': 'Ver Detalhes',
    'systemHealth': 'Saude do Sistema',
  };

  static const Map<String, String> _ruStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': 'Панель',
    'performanceMonitor': 'Монитор Производительности',
    'memoryOptimizer': 'Оптимизатор Памяти',
    'diskManagement': 'Управление Дисками',
    'processManager': 'Диспетчер Задач',
    'networkMonitor': 'Сетевой Монитор',
    'startupManager': 'Менеджер Автозагрузки',
    'systemOptimization': 'Оптимизация Системы',
    'performanceOptimizer': 'Оптимизатор Производительности',
    'cleanupHistory': 'История Очистки',
    'cDriveCleaner': 'Очистка Диска C',
    'logViewer': 'Просмотр Логов',
    'settings': 'Настройки',
    'about': 'О Программе',
    'systemInfo': 'Информация о Системе',
    'systemCleanup': 'Очистка Системы',
    'maintenanceTask': 'Задача Обслуживания',
    'maintenanceResult': 'Результат Обслуживания',
    'cpu': 'ЦП',
    'memory': 'Память',
    'disk': 'Диск',
    'network': 'Сеть',
    'gpu': 'Видеокарта',
    'start': 'Запустить',
    'stop': 'Остановить',
    'restart': 'Перезапустить',
    'save': 'Сохранить',
    'cancel': 'Отмена',
    'delete': 'Удалить',
    'edit': 'Редактировать',
    'add': 'Добавить',
    'refresh': 'Обновить',
    'export': 'Экспорт',
    'import': 'Импорт',
    'scan': 'Сканировать',
    'clean': 'Очистить',
    'optimize': 'Оптимизировать',
    'analyze': 'Анализировать',
    'success': 'Успешно',
    'error': 'Ошибка',
    'warning': 'Предупреждение',
    'info': 'Информация',
    'loading': 'Загрузка...',
    'noData': 'Нет Данных',
    'themeMode': 'Тема',
    'language': 'Язык',
    'autoStart': 'Автозапуск',
    'notifications': 'Уведомления',
    'systemOverview': 'Обзор Системы',
    'performanceMetrics': 'Показатели Производительности',
    'recentActivity': 'Недавняя Активность',
    'quickActions': 'Быстрые Действия',
    'oneClickOptimize': 'Оптимизация в Один Клик',
    'viewDetails': 'Подробнее',
    'systemHealth': 'Здоровье Системы',
  };

  static const Map<String, String> _arStrings = {
    'appName': 'SysMaster-Pro',
    'dashboard': 'لوحة التحكم',
    'performanceMonitor': 'مراقب الاداء',
    'memoryOptimizer': 'محسن الذاكرة',
    'diskManagement': 'ادارة الاقراص',
    'processManager': 'مدير العمليات',
    'networkMonitor': 'مراقب الشبكة',
    'startupManager': 'مدير بدء التشغيل',
    'systemOptimization': 'تحسين النظام',
    'performanceOptimizer': 'محسن الاداء',
    'cleanupHistory': 'سجل التنظيف',
    'cDriveCleaner': 'منظف القرص C',
    'logViewer': 'عارض السجلات',
    'settings': 'الاعدادات',
    'about': 'حول',
    'systemInfo': 'معلومات النظام',
    'systemCleanup': 'تنظيف النظام',
    'maintenanceTask': ' مهمة الصيانة',
    'maintenanceResult': 'نتيجة الصيانة',
    'cpu': 'المعالج',
    'memory': 'الذاكرة',
    'disk': 'القرص',
    'network': 'الشبكة',
    'gpu': 'كرت الشاشة',
    'start': 'تشغيل',
    'stop': 'ايقاف',
    'restart': 'اعادة التشغيل',
    'save': 'حفظ',
    'cancel': 'الغاء',
    'delete': 'حذف',
    'edit': 'تعديل',
    'add': 'اضافة',
    'refresh': 'تحديث',
    'export': 'تصدير',
    'import': 'استيراد',
    'scan': 'فحص',
    'clean': 'تنظيف',
    'optimize': 'تحسين',
    'analyze': 'تحليل',
    'success': 'نجاح',
    'error': 'خطا',
    'warning': 'تحذير',
    'info': 'معلومات',
    'loading': 'جاري التحميل...',
    'noData': 'لا توجد بيانات',
    'themeMode': 'وضع المظهر',
    'language': 'اللغة',
    'autoStart': 'بدء التشغيل التلقائي',
    'notifications': 'الاشعارات',
    'systemOverview': 'نظرة عامة على النظام',
    'performanceMetrics': 'مقاييس الاداء',
    'recentActivity': 'النشاط الاخير',
    'quickActions': 'اجراءات سريعة',
    'oneClickOptimize': 'تحسين بنقرة واحدة',
    'viewDetails': 'عرض التفاصيل',
    'systemHealth': 'صحة النظام',
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return [
      'en',
      'zh',
      'es',
      'fr',
      'de',
      'ja',
      'ko',
      'pt',
      'ru',
      'ar'
    ].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
