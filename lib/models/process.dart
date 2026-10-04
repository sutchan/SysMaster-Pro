// lib/models/process.dart v1.8.149
// 进程条目与风险等级模型。ProcessScreen 消费。

/// 进程风险等级。systemCore 为系统关键核心进程，界面禁止误杀。
enum RiskLevel { safe, warning, high, systemCore }

/// 单个进程的实时占用与状态快照。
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
