// 硬件采集 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/hardware_service.dart
export 'hardware_service_stub.dart'
    if (dart.library.io) 'hardware_service_real.dart';
