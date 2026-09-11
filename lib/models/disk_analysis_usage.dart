// 磁盘分析·用量与报告组：磁盘用量/报告/趋势模型。
part of 'disk_analysis.dart';

class DiskUsage with ValueEquality {
  final String driveLetter;
  final int totalSize;
  final int usedSize;
  final int freeSize;
  final double usagePercentage;

  DiskUsage({
    required this.driveLetter,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
  }) : usagePercentage = totalSize > 0 ? (usedSize / totalSize) * 100 : 0.0;

  // usagePercentage 由其余字段计算得出，不参与相等性判断
  @override
  List<Object?> get props => [driveLetter, totalSize, usedSize, freeSize];

  @override
  String toString() =>
      'DiskUsage{driveLetter: $driveLetter, usagePercentage: $usagePercentage}';
}

// 磁盘分析报告类
class DiskAnalysisReport with ValueEquality {
  final DateTime generatedAt;
  final DiskAnalysisResult result;
  final String reportId;
  final ReportFormat format;

  DiskAnalysisReport({
    required this.generatedAt,
    required this.result,
    required this.reportId,
    required this.format,
  });

  @override
  List<Object?> get props => [generatedAt, result, reportId, format];

  @override
  String toString() =>
      'DiskAnalysisReport{reportId: $reportId, generatedAt: $generatedAt}';
}

// 报告格式枚举
enum ReportFormat { html, pdf, json, txt }

// 磁盘使用趋势类
class DiskUsageTrend with ValueEquality {
  final String driveLetter;
  final List<DiskUsageTrendPoint> points;
  final TrendPeriod period;

  DiskUsageTrend({
    required this.driveLetter,
    required this.points,
    required this.period,
  });

  @override
  List<Object?> get props => [driveLetter, points, period];

  @override
  String toString() =>
      'DiskUsageTrend{driveLetter: $driveLetter, period: $period, pointCount: ${points.length}}';
}

// 磁盘使用趋势数据点类
class DiskUsageTrendPoint with ValueEquality {
  final DateTime timestamp;
  final int usedSpace;
  final int freeSpace;
  final double usagePercentage;

  DiskUsageTrendPoint({
    required this.timestamp,
    required this.usedSpace,
    required this.freeSpace,
  }) : usagePercentage = (usedSpace + freeSpace) > 0
           ? (usedSpace / (usedSpace + freeSpace)) * 100
           : 0.0;

  // usagePercentage 由其余字段计算得出，不参与相等性判断
  @override
  List<Object?> get props => [timestamp, usedSpace, freeSpace];

  @override
  String toString() =>
      'DiskUsageTrendPoint{timestamp: $timestamp, usagePercentage: $usagePercentage}';
}

// 趋势周期枚举
enum TrendPeriod { last24Hours, last7Days, last30Days, last90Days, lastYear }
