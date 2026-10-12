// lib/models/process.dart v1.8.160
// 进程条目与风险等级模型。ProcessScreen 消费。

/// 进程风险等级。systemCore 为系统关键核心进程，界面禁止误杀。
///
/// ⚠️ v1.8.160 新增 [unknown]：本工具**没有**任何安全评估能力
///（无病毒库、无签名校验、无行为分析）。此前 [riskOfProcessName] 对
/// 所有不在白名单中的进程返回 [safe]，界面遂渲染成绿色「安全受信」——
/// 即**凭「不在内核白名单里」就断言该进程安全**。这与「未测得被渲染成
/// 正常」是同一类缺陷，只是方向相反：那次是把「没测到」说成「正常」，
/// 这次是把「没评估」说成「安全」。对安全类工具而言后者危害更大：
/// 用户正是依据这个徽章判断该不该结束进程、该不该放行某个程序。
/// ⇒ 未评估就如实渲染为中性「未评估」。
enum RiskLevel { safe, warning, high, systemCore, unknown }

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
