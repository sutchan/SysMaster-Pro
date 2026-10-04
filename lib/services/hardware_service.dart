// 硬件采集 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/hardware_service.dart v1.8.146
export 'hardware_service_web.dart'
    if (dart.library.io) 'hardware_service_io.dart';
