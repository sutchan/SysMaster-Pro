import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class ProcessScreen extends StatefulWidget {
  final List<ProcessItem> processes;
  final Function(int pid) onKillProcess;

  const ProcessScreen({
    super.key,
    required this.processes,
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

  void _confirmKill(ProcessItem process) {
    showDialog(
      context: context,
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
            onPressed: () {
              Navigator.pop(ctx);
              widget.onKillProcess(process.pid);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('已终止进程 ${process.name} (PID: ${process.pid})')),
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
          // 顶部汇总
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.apps, size: 20, color: AppTheme.primaryLight),
                      const SizedBox(width: 8),
                      Text(
                        '活动进程: ${widget.processes.length} 个',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '总 CPU: ${totalCpu.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 13, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted, fontFamily: 'monospace'),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '总物理内存: ${(totalMem / 1024).toStringAsFixed(2)} GB',
                        style: TextStyle(fontSize: 13, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),
                // 搜索框
                SizedBox(
                  width: 220,
                  height: 36,
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: '搜索进程名或 PID...',
                      hintStyle: const TextStyle(fontSize: 12),
                      prefixIcon: const Icon(Icons.search, size: 16),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                      filled: true,
                      fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                      ),
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 表头
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const SizedBox(width: 80, child: Text('PID', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                const Expanded(flex: 3, child: Text('进程映像名称', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                const SizedBox(width: 90, child: Text('状态', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                _buildSortHeader('CPU 占用', 'cpu', 100),
                _buildSortHeader('内存占用', 'memory', 110),
                const SizedBox(width: 90, child: Text('安全等级', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                const SizedBox(width: 70, child: Text('操作', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // 进程列表
          Expanded(
            child: filteredProcesses.isEmpty
                ? const Center(child: Text('未找到匹配的进程'))
                : ListView.builder(
                    itemCount: filteredProcesses.length,
                    itemBuilder: (context, index) {
                      final p = filteredProcesses[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 80,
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
                                  Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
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
                              width: 100,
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
                              width: 110,
                              child: Text(
                                p.memoryMB >= 1024 ? '${(p.memoryMB / 1024).toStringAsFixed(2)} GB' : '${p.memoryMB.toStringAsFixed(0)} MB',
                                style: const TextStyle(fontSize: 13, fontFamily: 'monospace', fontWeight: FontWeight.bold),
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: _buildRiskBadge(p.risk),
                            ),
                            SizedBox(
                              width: 70,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: IconButton(
                                  icon: const Icon(Icons.close, size: 16, color: AppTheme.dangerRose),
                                  tooltip: '结束进程',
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
    if (risk == RiskLevel.safe) {
      return const StatusBadge(text: '安全系统', color: AppTheme.successGreen);
    } else if (risk == RiskLevel.warning) {
      return const StatusBadge(text: '建议关注', color: AppTheme.warningAmber);
    } else {
      return const StatusBadge(text: '高风险', color: AppTheme.dangerRose);
    }
  }
}
