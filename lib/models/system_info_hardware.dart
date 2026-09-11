// 系统硬件信息模型（从 system_info.dart 抽离）：CPU/内存/磁盘/主板/显卡/温度。
// 注意：此处的 SystemNetworkAdapter/SystemNetworkSpeed 定义位于 system_info_system.dart，
// 与 network 监控域模型中的同名类属于不同域，请勿合并。

import 'package:sysmaster_pro/utils/value_equality.dart';

// CPU信息
class CpuInfo with ValueEquality {
  final String model;
  final String manufacturer;
  final int cores;
  final int threads;
  final double baseFrequency;
  final double maxFrequency;
  final int cacheSize;
  final double temperature;

  CpuInfo({
    required this.model,
    required this.manufacturer,
    required this.cores,
    required this.threads,
    required this.baseFrequency,
    required this.maxFrequency,
    required this.cacheSize,
    required this.temperature,
  });

  @override
  List<Object?> get props => [
    model,
    manufacturer,
    cores,
    threads,
    baseFrequency,
    maxFrequency,
    cacheSize,
    temperature,
  ];

  @override
  String toString() {
    return 'CpuInfo{model: $model, cores: $cores, threads: $threads, baseFrequency: $baseFrequency}';
  }
}

// 内存信息
class MemoryInfo with ValueEquality {
  final int totalMemory;
  final int availableMemory;
  final String memoryType;
  final int frequency;
  final int modulesCount;
  final int virtualMemoryTotal;
  final int virtualMemoryAvailable;

  MemoryInfo({
    required this.totalMemory,
    required this.availableMemory,
    required this.memoryType,
    required this.frequency,
    required this.modulesCount,
    required this.virtualMemoryTotal,
    required this.virtualMemoryAvailable,
  });

  @override
  List<Object?> get props => [
    totalMemory,
    availableMemory,
    memoryType,
    frequency,
    modulesCount,
    virtualMemoryTotal,
    virtualMemoryAvailable,
  ];

  @override
  String toString() {
    return 'MemoryInfo{totalMemory: $totalMemory, availableMemory: $availableMemory, frequency: $frequency}';
  }
}

// 系统磁盘信息
class SystemDiskInfo with ValueEquality {
  final String driveLetter;
  final String name;
  final String fileSystem;
  final int totalSize;
  final int usedSize;
  final int freeSize;
  final String model;
  final String manufacturer;
  final String interfaceType;

  SystemDiskInfo({
    required this.driveLetter,
    required this.name,
    required this.fileSystem,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
    required this.model,
    required this.manufacturer,
    required this.interfaceType,
  });

  @override
  List<Object?> get props => [
    driveLetter,
    name,
    fileSystem,
    totalSize,
    usedSize,
    freeSize,
    model,
    manufacturer,
    interfaceType,
  ];

  @override
  String toString() {
    return 'SystemDiskInfo{driveLetter: $driveLetter, name: $name, totalSize: $totalSize, freeSize: $freeSize}';
  }
}

// 主板信息
class MotherboardInfo with ValueEquality {
  final String model;
  final String manufacturer;
  final String biosVersion;
  final String biosDate;
  final String chipset;
  final double temperature;

  MotherboardInfo({
    required this.model,
    required this.manufacturer,
    required this.biosVersion,
    required this.biosDate,
    required this.chipset,
    required this.temperature,
  });

  @override
  List<Object?> get props => [
    model,
    manufacturer,
    biosVersion,
    biosDate,
    chipset,
    temperature,
  ];

  @override
  String toString() {
    return 'MotherboardInfo{model: $model, manufacturer: $manufacturer, biosVersion: $biosVersion}';
  }
}

// 显卡信息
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
