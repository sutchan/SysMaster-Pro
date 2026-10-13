// 硬件采集 · Web 平台桩（无 dart:io 依赖，避免 Web 编译失败）
// path: lib/services/hardware_service_web.dart v1.8.161
//
// T-19：与原生实现统一返回 [PlatformCallResult] 三态契约。
// Web 无法调用 PowerShell/CIM，**如实返回 failed**——绝不把演示占位数据
// 冒充成实测结果（这是本仓库的头号反模式，见 platform_call_result.dart）。
// [fallback] 常量保留，仅供「用户主动查看演示数据」时显式引用。
import '../models/system_models.dart';
import 'platform_call_result.dart';

/// Web 平台硬件采集桩。
class HardwareService {
  /// 演示占位数据。**仅供原型/文档演示**，不是任何机器的实测结果。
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

  /// Web 平台恒为 `failed`：无任何真实数据可报。
  static Future<PlatformCallResult<HardwareSpec>> collect() async {
    // 工厂构造器不可 const。
    return PlatformCallResult<HardwareSpec>.failed(
      'Web 平台无法调用 PowerShell/CIM 采集真实硬件信息，'
      '下方硬件规格为演示占位数据而非本机实测值',
    );
  }
}