import 'package:flutter/material.dart';

enum RiskLevel { safe, warning, high, systemCore }
enum LogLevel { info, success, warning, error }
enum UiMode { simple, expert }
enum AppThemeMode { light, dark, highContrast }

class SystemMetric {
  final double cpuPercent;
  final double cpuTemp;
  final double cpuFreqGHz;
  final List<double> cpuCoreUsages; // 16核详细负载
  final double ramUsedGB;
  final double ramTotalGB;
  final double gpuPercent;
  final double gpuTemp;
  final double vramUsedGB;
  final double vramTotalGB;
  final double diskUsedGB;
  final double diskTotalGB;
  final double netDownloadMBs;
  final double netUploadMBs;
  final int pingMs;
  final int healthScore;

  const SystemMetric({
    required this.cpuPercent,
    required this.cpuTemp,
    required this.cpuFreqGHz,
    required this.cpuCoreUsages,
    required this.ramUsedGB,
    required this.ramTotalGB,
    required this.gpuPercent,
    required this.gpuTemp,
    required this.vramUsedGB,
    required this.vramTotalGB,
    required this.diskUsedGB,
    required this.diskTotalGB,
    required this.netDownloadMBs,
    required this.netUploadMBs,
    required this.pingMs,
    required this.healthScore,
  });

  double get ramPercent => (ramUsedGB / ramTotalGB) * 100.0;
  double get vramPercent => (vramUsedGB / vramTotalGB) * 100.0;
  double get diskPercent => (diskUsedGB / diskTotalGB) * 100.0;
  double get ramFreeGB => ramTotalGB - ramUsedGB;
  double get diskFreeGB => diskTotalGB - diskUsedGB;
}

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

class ProcessItem {
  final int pid;
  final String name;
  final String user;
  double cpu;
  double memoryMB;
  double diskMBs;
  String status;
  final RiskLevel risk;
  final String description;
  final bool isSystemCore; // 系统关键核心进程，禁止误杀

  ProcessItem({
    required this.pid,
    required this.name,
    required this.user,
    required this.cpu,
    required this.memoryMB,
    required this.diskMBs,
    required this.status,
    required this.risk,
    required this.description,
    this.isSystemCore = false,
  });
}

class CleanCategory {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final double sizeMB;
  final int fileCount;
  bool isSelected;
  bool isCleaned;

  CleanCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.sizeMB,
    required this.fileCount,
    this.isSelected = true,
    this.isCleaned = false,
  });
}

class LargeFileItem {
  final String name;
  final String path;
  final double sizeGB;
  final String category; // '视频媒体', '安装包', '虚拟机/镜像', '数据库缓存'
  final DateTime lastModified;
  bool isSelected;

  LargeFileItem({
    required this.name,
    required this.path,
    required this.sizeGB,
    required this.category,
    required this.lastModified,
    this.isSelected = false,
  });
}

class StartupItem {
  final String id;
  final String name;
  final String publisher;
  final String path;
  final String type; // '注册表启动项', 'Windows 服务', '计划任务'
  final String impact; // 高 / 中 / 低
  final double bootDelaySeconds;
  bool isEnabled;

  StartupItem({
    required this.id,
    required this.name,
    required this.publisher,
    required this.path,
    required this.type,
    required this.impact,
    required this.bootDelaySeconds,
    this.isEnabled = true,
  });
}

class NetworkConnection {
  final String protocol; // TCP / UDP
  final String localAddress;
  final String remoteAddress;
  final String state; // ESTABLISHED, LISTENING, TIME_WAIT
  final String processName;
  final int pid;

  NetworkConnection({
    required this.protocol,
    required this.localAddress,
    required this.remoteAddress,
    required this.state,
    required this.processName,
    required this.pid,
  });
}

class NetworkAppUsage {
  final String appName;
  final String icon;
  final double downloadMB;
  final double uploadMB;
  final double currentSpeedMBs;

  NetworkAppUsage({
    required this.appName,
    required this.icon,
    required this.downloadMB,
    required this.uploadMB,
    required this.currentSpeedMBs,
  });
}

class OptimizationItem {
  final String id;
  final String category;
  final String title;
  final String description;
  final String gain;
  bool isApplied;
  final bool recommended;

  OptimizationItem({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.gain,
    this.isApplied = false,
    this.recommended = true,
  });
}

class LogRecord {
  final String id;
  final DateTime timestamp;
  final LogLevel level;
  final String module;
  final String message;

  LogRecord({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.module,
    required this.message,
  });
}

/// 维护动作类型（与 MaintenanceExecutor 的维护例程一一对应）。
///
/// 当前应用维护能力为模拟实现（无真实系统 API 调用），执行器按类型产出
/// 模拟的释放量/巡检结论，供空闲触发器真实调度。
enum MaintenanceAction {
  /// 垃圾清理：清理系统临时文件、回收站、更新备份。
  junkCleanup,

  /// 内存整理：释放未激活应用物理内存工作集。
  memoryTrim,

  /// 自启巡检：校验注册表 Run 键值与启动文件夹异常注入。
  startupInspection,

  /// 日志归档：归档清理超过 30 天的历史日志流水。
  logArchive,

  /// 自定义计划：仅做静默巡检登记，不释放资源。
  custom,
}

class MaintenanceTask {
  final String id;
  final String name;
  final String schedule;

  /// 上次运行时间。由用户操作或智能空闲感知触发器写入。
  String lastRun;
  final String target;
  bool isEnabled;

  /// 维护动作类型，决定空闲触发器调用 MaintenanceExecutor 的哪个例程。
  final MaintenanceAction action;

  MaintenanceTask({
    required this.id,
    required this.name,
    required this.schedule,
    required this.lastRun,
    required this.target,
    this.isEnabled = true,
    this.action = MaintenanceAction.custom,
  });
}
