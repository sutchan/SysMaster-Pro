// lib/services/system/process_analyzer_service.dart v1.8.50
// 进程风险分析服务（进程风险分析 Requirement）。
// 提供进程详情、风险评估、资源使用、依赖分析与综合报告。
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/services/system/process_manager_service.dart';

/// 进程风险分析服务。
class ProcessAnalyzerService implements ProcessAnalyzerPort {
  ProcessAnalyzerService._();

  /// 获取单例实例。
  static final ProcessAnalyzerService instance = ProcessAnalyzerService._();

  // 进程管理服务（单例工厂，返回同一实例）
  final ProcessManagerService _processManager = ProcessManagerService();

  /// 从进程列表中按 PID 查找进程，找不到返回 null。
  ProcessInfo? _findProcess(List<ProcessInfo> list, int pid) {
    for (final p in list) {
      if (p.pid == pid) return p;
    }
    return null;
  }

  /// 根据 PID 获取进程详情（Requirement: 进程详情与优先级）。
  @override
  Future<ProcessDetail?> getProcessDetail(int pid) async {
    final list = await _processManager.getProcesses();
    final info = _findProcess(list, pid);
    if (info == null) return null;
    return ProcessDetail(
      basicInfo: info,
      detailedInfo: {
        'path': info.path,
        'username': info.username,
        'priority': info.priority.name,
        'status': info.status.name,
        'startTime': info.startTime.toIso8601String(),
      },
    );
  }

  /// 评估进程风险等级（Requirement: 进程风险分析）。
  @override
  Future<ProcessRiskAssessment> assessProcessRisk(int pid) async {
    final detail = await getProcessDetail(pid);
    if (detail == null) {
      return const ProcessRiskAssessment(
        riskLevel: RiskLevel.low,
        score: 0,
        factors: ['进程不存在或已退出'],
        recommendation: '无需处理。',
      );
    }
    final info = detail.basicInfo;
    double score = 0;
    final factors = <String>[];

    if (info.status == ProcessStatus.notResponding) {
      score += 40;
      factors.add('进程未响应');
    }
    if (info.cpuUsage > 50) {
      score += 25;
      factors.add('CPU 占用偏高（${info.cpuUsage.toStringAsFixed(0)}%）');
    }
    if (info.memoryUsage > 500 * 1024 * 1024) {
      score += 20;
      factors.add('内存占用超过 500MB');
    }
    final lowerPath = info.path.toLowerCase();
    if (lowerPath.contains('temp') || lowerPath.contains('appdata')) {
      score += 15;
      factors.add('位于临时/用户数据目录，可能为非系统进程');
    }
    if (info.username.toLowerCase() == 'system' ||
        info.username.toLowerCase() == 'local service') {
      score -= 20;
      factors.add('系统账户运行，可信度较高');
    }

    score = score.clamp(0, 100);
    final riskLevel = score >= 75
        ? RiskLevel.critical
        : score >= 50
            ? RiskLevel.high
            : score >= 25
                ? RiskLevel.medium
                : RiskLevel.low;
    final recommendation = switch (riskLevel) {
      RiskLevel.low => '风险较低，可正常管理。',
      RiskLevel.medium => '建议确认用途后再操作。',
      RiskLevel.high => '操作前请二次确认，避免误伤关键程序。',
      RiskLevel.critical => '高风险：结束进程可能导致系统不稳定，请谨慎。',
    };

    return ProcessRiskAssessment(
      riskLevel: riskLevel,
      score: score,
      factors: factors,
      recommendation: recommendation,
    );
  }

  /// 分析进程资源使用（Requirement: 进程风险分析）。
  Future<ProcessResourceStats> analyzeResourceUsage(int pid) async {
    final list = await _processManager.getProcesses();
    final target = _findProcess(list, pid);
    final running = list.where((p) => p.status == ProcessStatus.running).length;
    final totalCpu = list.fold(0.0, (s, p) => s + p.cpuUsage);
    final totalMem = list.fold(0, (s, p) => s + p.memoryUsage);
    return ProcessResourceStats(
      totalProcesses: list.length,
      runningProcesses: running,
      totalCpuUsage: totalCpu,
      totalMemoryUsage: totalMem,
      availableMemory: totalMem,
      totalMemory: totalMem + (target?.memoryUsage ?? 0),
    );
  }

  /// 分析进程依赖项（Requirement: 进程风险分析）。
  @override
  Future<List<ProcessDependency>> analyzeDependencies(int pid) async {
    // 通过 wmic 查询进程加载的模块路径（SEC-001：不拼接命令字符串）。
    final result = await _processManager.queryDependencies(pid);
    return result
        .map((path) => ProcessDependency(
              name: path.split(RegExp(r'[\\/]')).last,
              path: path,
              isSigned: path.toLowerCase().contains('windows'),
            ),)
        .toList();
  }

  /// 生成进程综合报告（Requirement: 进程风险分析）。
  Future<Map<String, dynamic>> generateProcessReport(int pid) async {
    final detail = await getProcessDetail(pid);
    final risk = await assessProcessRisk(pid);
    final stats = await analyzeResourceUsage(pid);
    final deps = await analyzeDependencies(pid);
    return {
      'pid': pid,
      'name': detail?.basicInfo.name ?? '未知',
      'risk': risk.toJson(),
      'resourceStats': stats.toJson(),
      'dependencies': deps.map((d) => d.toJson()).toList(),
    };
  }
}
