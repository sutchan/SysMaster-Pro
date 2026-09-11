// 硬件信息·显示与温度组：GPU 与温度传感器模型。
part of 'system_info_hardware.dart';

class GpuInfo with ValueEquality {
  final String model;
  final String manufacturer;
  final int memorySize;
  final String driverVersion;
  final double temperature;
  final double usage;

  GpuInfo({
    required this.model,
    required this.manufacturer,
    required this.memorySize,
    required this.driverVersion,
    required this.temperature,
    required this.usage,
  });

  @override
  List<Object?> get props => [
    model,
    manufacturer,
    memorySize,
    driverVersion,
    temperature,
    usage,
  ];

  @override
  String toString() {
    return 'GpuInfo{model: $model, manufacturer: $manufacturer, memorySize: $memorySize}';
  }
}

// 温度信息
class TemperatureInfo with ValueEquality {
  final double cpuTemperature;
  final double gpuTemperature;
  final double motherboardTemperature;
  final double hddTemperature;

  TemperatureInfo({
    required this.cpuTemperature,
    required this.gpuTemperature,
    required this.motherboardTemperature,
    required this.hddTemperature,
  });

  @override
  List<Object?> get props => [
    cpuTemperature,
    gpuTemperature,
    motherboardTemperature,
    hddTemperature,
  ];

  @override
  String toString() {
    return 'TemperatureInfo{cpuTemperature: $cpuTemperature, gpuTemperature: $gpuTemperature, motherboardTemperature: $motherboardTemperature}';
  }
}
