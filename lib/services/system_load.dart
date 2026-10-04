// 系统负载采样 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/system_load.dart
export 'system_load_stub.dart'
    if (dart.library.io) 'system_load_real.dart';
