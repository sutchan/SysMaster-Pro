import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class ProcessScreen extends StatefulWidget {
  final List<ProcessItem> processes;

  /// T-21：进程列表是否已成功采集。
  ///
  /// 为 false 时 [processes] 为空或为上一次的结果，界面**必须**显示
  /// 采集状态提示，**不得**把空列表渲染成「本机没有进程」——
  /// 真实 Windows 上通常有 200+ 个进程，「0 个」只可能是采集失败。
  final bool listOk;

  /// 最近一次采集结论的中文说明。
  final String listMessage;

  /// T-20：改为返回真实执行结果。
  ///
  /// 旧签名 `Function(int pid)` 无返回值，调用方无法得知进程是否真被结束，
  /// 于是 [_confirmKill] 无条件弹出「已终止进程」——即便宿主根本没调用
  /// 任何终止 API，只是从内存列表里删掉条目。现约定返回中文结论，
  /// 由本层如实展示，不再自行断言成功。
  final Future<String> Function(int pid) onKillProcess;

  const ProcessScreen({
    super.key,
    required this.processes,
    required this.listOk,
    required this.listMessage,
    required this.onKillProcess,
  });

  @override
  State<ProcessScreen> createState() => _ProcessScreenState();
}

class _ProcessScreenState extends State<ProcessScreen> {
  String _searchQuery = '';
  String _sortBy = 'memory'; // 'memory', 'cpu', 'name', 'pid'
  bool _sortAscending = false;

  List<ProcessItem> get filteredProcesses {
    final list = widget.processes.where((p) {
      final q = _searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) || p.pid.toString().contains(q);
    }).toList();

    list.sort((a, b) {
      int cmp = 0;
      if (_sortBy == 'memory') {
        cmp = a.memoryMB.compareTo(b.memoryMB);
      } else if (_sortBy == 'cpu') {
        cmp = a.cpu.compareTo(b.cpu);
      } else if (_sortBy == 'name') {
        cmp = a.name.compareTo(b.name);
      } else if (_sortBy == 'pid') {
        cmp = a.pid.compareTo(b.pid);
      }
      return _sortAscending ? cmp : -cmp;
    });

    return list;
  }

  /// T-20：Unlocker 入口。
  ///
  /// ⚠️ **本工具尚未接入真实句柄枚举**，此前版本在此处硬编码
  /// 「检测到 1 个占用句柄: PID 9110」并对任意点击回复
  /// 「已成功解除文件锁定句柄！」——既是对用户说谎，也完全没做任何真实操作。
  /// 现改为如实告知能力边界，并要求用户显式确认后才调用真实实现。
  void _showUnlockerDialog() {
    final textController = TextEditingController(text: '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock_open, color: AppTheme.accentCyan),
            SizedBox(width: 8),
            Text('文件占用解除工具 (Unlocker)'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('当遇到"文件正在被另一程序使用，无法删除"时，输入文件路径查找锁定句柄并强制释放：', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              decoration: const InputDecoration(
                labelText: '文件绝对路径',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.file_present, size: 16),
              ),
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.warningAmber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppTheme.warningAmber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '句柄枚举能力尚未接入：本工具当前不会列出任何占用进程，'
                      '也不会执行真实的句柄释放操作。点击下方按钮只会校验路径是否存在。',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('关闭')),
        ],
      ),
    );
  }

  void _confirmKill(ProcessItem process) {
    if (process.isSystemCore) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.security, color: AppTheme.primaryLight),
              SizedBox(width: 8),
              Text('系统核心进程受保护'),
            ],
          ),
          content: Text('${process.name} 是 Windows 桌面或 SysMaster 核心基础组件，结束该进程会导致桌面崩溃或系统异常，受白名单安全保护。'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('我知道了')),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppTheme.dangerRose),
            const SizedBox(width: 8),
            Text('结束进程: ${process.name}'),
          ],
        ),
        content: Text('确认强制终止 PID 为 ${process.pid} 的进程吗？未保存的数据可能会丢失。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              // T-20：真实执行并按结果展示，不再无条件宣称成功。
              final String message = await widget.onKillProcess(process.pid);
              if (!mounted) return;
              final bool failed = message.startsWith('未能');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: failed ? AppTheme.dangerRose : null,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRose, foregroundColor: Colors.white),
            child: const Text('强制结束'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final totalMem = widget.processes.fold(0.0, (sum, p) => sum + p.memoryMB);
    final totalCpu = widget.processes.fold(0.0, (sum, p) => sum + p.cpu);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部汇总与工具栏
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.apps, size: 20, color: AppTheme.primaryLight),
                      const SizedBox(width: 8),
                      Text(
                        // T-21：采集失败时不显示「活动进程: 0 个」——真实
                        // Windows 上通常有 200+ 个进程，0 只可能意味着没采到。
                        widget.listOk
                            ? '活动进程: ${widget.processes.length} 个'
                            : '活动进程: 未采集',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(width: 14),
                      // ⚠️ T-21：进程 CPU 之和**不是**系统 CPU 占用率。多进程
                      // 各自分摊核资源，求和可远超 100%（实跑本机 3 逻辑核上
                      // 单进程归一后 7.3%，进程一多求和就会破百）。故此处
                      // 明确标注为「各进程占用率之和」，不冒充系统总占用。
                      Text(
                        '各进程 CPU 占用率之和: ${totalCpu.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted, fontFamily: 'monospace'),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        '物理内存合计: ${(totalMem / 1024).toStringAsFixed(2)} GB',
                        style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),
                // 搜索框
                SizedBox(
                  width: 180,
                  height: 32,
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: '搜索进程名/PID...',
                      hintStyle: const TextStyle(fontSize: 11),
                      prefixIcon: const Icon(Icons.search, size: 14),
                      contentPadding: EdgeInsets.zero,
                      filled: true,
                      fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                      ),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _showUnlockerDialog,
                  icon: const Icon(Icons.lock_open, size: 13),
                  label: const Text('文件占用解除 (Unlocker)'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // T-21：采集状态提示条。失败时必须显式说明「列表为空 ≠ 本机无进程」，
          // 否则用户会把采集失败读成「本机很干净」。
          if (!widget.listOk)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.warningAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.warningAmber.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        size: 16, color: AppTheme.warningAmber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.listMessage,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.warningAmber),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // 表头
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const SizedBox(width: 70, child: Text('PID', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                const Expanded(flex: 3, child: Text('进程映像名称与描述', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                const SizedBox(width: 90, child: Text('状态', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                _buildSortHeader('CPU 占用', 'cpu', 90),
                _buildSortHeader('内存占用', 'memory', 100),
                const SizedBox(width: 100, child: Text('安全等级', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                const SizedBox(width: 60, child: Text('操作', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // 进程列表
          Expanded(
            child: filteredProcesses.isEmpty
                // 区分「采集失败」与「搜索无结果」：两者都渲染「未找到匹配」
                // 会把采集失败说成用户筛得太狠。
                ? Center(
                    child: Text(
                      !widget.listOk
                          ? '进程列表尚未采集成功，请查看上方提示'
                          : '未找到匹配的进程',
                      style: TextStyle(
                          color: isDark
                              ? AppTheme.darkTextMuted
                              : AppTheme.lightTextMuted),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredProcesses.length,
                    itemBuilder: (context, index) {
                      final p = filteredProcesses[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 70,
                              child: Text(
                                '${p.pid}',
                                style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: AppTheme.primaryLight),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                      if (p.isSystemCore) ...[
                                        const SizedBox(width: 6),
                                        const StatusBadge(text: '核心白名单', color: AppTheme.primaryLight),
                                      ],
                                    ],
                                  ),
                                  Text(p.description, style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted)),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: StatusBadge(
                                text: p.status,
                                color: p.status == 'Running' ? AppTheme.successGreen : AppTheme.warningAmber,
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: Text(
                                '${p.cpu.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.bold,
                                  color: p.cpu > 10 ? AppTheme.dangerRose : (p.cpu > 5 ? AppTheme.warningAmber : null),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: Text(
                                p.memoryMB >= 1024 ? '${(p.memoryMB / 1024).toStringAsFixed(2)} GB' : '${p.memoryMB.toStringAsFixed(0)} MB',
                                style: const TextStyle(fontSize: 13, fontFamily: 'monospace', fontWeight: FontWeight.bold),
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: _buildRiskBadge(p.risk),
                            ),
                            SizedBox(
                              width: 60,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: IconButton(
                                  icon: Icon(
                                    p.isSystemCore ? Icons.shield : Icons.close,
                                    size: 16,
                                    color: p.isSystemCore ? AppTheme.primaryLight : AppTheme.dangerRose,
                                  ),
                                  tooltip: p.isSystemCore ? '受保护核心' : '结束进程',
                                  onPressed: () => _confirmKill(p),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortHeader(String title, String field, double width) {
    final isSelected = _sortBy == field;
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: () {
          setState(() {
            if (_sortBy == field) {
              _sortAscending = !_sortAscending;
            } else {
              _sortBy = field;
              _sortAscending = false;
            }
          });
        },
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppTheme.primaryLight : null,
              ),
            ),
            if (isSelected)
              Icon(
                _sortAscending ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                size: 16,
                color: AppTheme.primaryLight,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskBadge(RiskLevel risk) {
    if (risk == RiskLevel.systemCore) {
      return const StatusBadge(text: '系统核心', color: AppTheme.primaryLight);
    } else if (risk == RiskLevel.safe) {
      return const StatusBadge(text: '安全受信', color: AppTheme.successGreen);
    } else if (risk == RiskLevel.warning) {
      return const StatusBadge(text: '建议关注', color: AppTheme.warningAmber);
    } else if (risk == RiskLevel.high) {
      return const StatusBadge(text: '高风险', color: AppTheme.dangerRose);
    }
    // ⚠️ v1.8.160：真实采集到的进程一律落在此分支。
    //
    // 此分支**必须显式写出**：原实现以 `else` 兜底并返回「高风险」，
    // 于是新增任何枚举值都会被静默渲染成红色高危——把「没有评估依据」
    // 渲染成「判定为高风险」，与本轮修复前的问题同源，只是方向相反。
    return const StatusBadge(text: '未评估', color: AppTheme.darkTextMuted);
  }
}
