// lib/models/hardware_spec.dart v1.8.149
// 宿主机硬件规格与 SSD S.M.A.R.T. 信息。
// 由 hardware_service（条件导出）采集，AboutScreen 异步展示。

/// 宿主机硬件规格总览。
class HardwareSpec {
  final String cpuModel;
  final String gpuModel;
  final String memorySpec;
  final String motherboard;
  final String osVersion;
  final DiskSmartInfo primaryDiskSmart;

  const HardwareSpec({
    required this.cpuModel,
    required this.gpuModel,
    required this.memorySpec,
    required this.motherboard,
    required this.osVersion,
    required this.primaryDiskSmart,
  });
}

/// 主板 SSD 的 S.M.A.R.T. 健康与寿命数据。
class DiskSmartInfo {
  final String model;
  final String interfaceType;
  final double healthPercent;
  final double tempCelsius;
  final double totalWrittenTB;
  final double totalReadTB;
  final int powerOnHours;
  final String status;

  const DiskSmartInfo({
    required this.model,
    required this.interfaceType,
    required this.healthPercent,
    required this.tempCelsius,
    required this.totalWrittenTB,
    required this.totalReadTB,
    required this.powerOnHours,
    required this.status,
  });
}
