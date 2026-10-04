// 硬件采集 · Web / 非 Windows 平台桩（无 dart:io 依赖，避免 Web 编译失败）
// path: lib/services/hardware_service_stub.dart
import '../models/system_models.dart';

/// Web 平台无法调用 PowerShell/WMI，返回与文档一致的演示占位数据。
class HardwareService {
  static const HardwareSpec fallback = HardwareSpec(
    cpuModel: 'Intel Core i7-13700K (16 核 / 24 线程 · 最大睿频 5.4 GHz)',
    gpuModel: 'NVIDIA GeForce RTX 4070 Ti (12GB GDDR6X · PCIe 4.0 x16)',
    memorySpec: '32 GB DDR5 6000MHz (双通道 2x16GB · CL30 XMP 3.0)',
    motherboard: 'ASUS ROG STRIX Z790-A GAMING WIFI (UEFI v1802)',
    osVersion: 'Windows 11 Pro 23H2 (OS 内部版本 22631.3880 · 64 位)',
    primaryDiskSmart: DiskSmartInfo(
      model: 'Samsung SSD 990 PRO 2TB (NVMe PCIe 4.0 x4)',
      interfaceType: 'NVMe 2.0 / PCIe 4.0 x4',
      healthPercent: 98.0,
      tempCelsius: 41.0,
      totalWrittenTB: 38.4,
      totalReadTB: 42.1,
      powerOnHours: 2480,
      status: '健康状况优异 (S.M.A.R.T. 正常)',
    ),
  );

  static Future<HardwareSpec> collect() async => fallback;
}
