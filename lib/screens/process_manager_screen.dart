// lib/screens/process_manager_screen.dart v1.7.3 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/providers/process_manager_provider.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class ProcessManagerScreen extends StatefulWidget {
  const ProcessManagerScreen({super.key});

  @override
  State<ProcessManagerScreen> createState() => _ProcessManagerScreenState();
}

class _ProcessManagerScreenState extends State<ProcessManagerScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 进入页面即加载真实进程数据（底层 ProcessManagerService 通过 Get-Process 采集）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProcessManagerProvider>(context, listen: false)
          .loadProcesses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  SysBadgeVariant _statusBadge(ProcessStatus s) {
    switch (s) {
      case ProcessStatus.running:
        return SysBadgeVariant.success;
      case ProcessStatus.suspended:
        return SysBadgeVariant.info;
      case ProcessStatus.notResponding:
        return SysBadgeVariant.warning;
      case ProcessStatus.terminated:
        return SysBadgeVariant.destructive;
    }
  }

  String _statusText(ProcessStatus s) {
    switch (s) {
      case ProcessStatus.running:
        return '运行中';
      case ProcessStatus.suspended:
        return '已暂停';
      case ProcessStatus.notResponding:
        return '未响应';
      case ProcessStatus.terminated:
        return '已终止';
    }
  }

  String _formatMemory(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(0)} MB';
  }

  Future<void> _confirmTerminate(ProcessInfo p) async {
    final confirmed = await showSysConfirm(
      context: context,
      title: '终止进程',
      message: '确定要终止进程「${p.name}」（PID ${p.pid}）吗？\n'
          '该操作不可撤销，可能导致相关程序异常退出。',
      confirmLabel: '终止',
      cancelLabel: '取消',
      destructive: true,
    );
    if (confirmed != true) return;
    final provider =
        Provider.of<ProcessManagerProvider>(context, listen: false);
    final ok = await provider.terminateProcess(p.pid, true);
    if (!mounted) return;
    SysToast.show(
      context,
      ok ? '已终止进程 ${p.name}' : '终止进程失败：${provider.errorMessage}',
      type: ok ? SysToastType.success : SysToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProcessManagerProvider>(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      key: const Key('screen-process'),
      appBar: AppBar(
        title: const Text('进程管理'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
            onPressed: provider.isLoading
                ? null
                : () {
                    provider.refreshProcesses();
                    SysToast.show(context, '正在刷新进程列表…',
                        type: SysToastType.info);
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStats(provider),
          _buildToolbar(provider),
          Expanded(child: _buildBody(provider, cs)),
        ],
      ),
    );
  }

  Widget _buildStats(ProcessManagerProvider provider) {
    final stats = provider.resourceStats;
    final items = [
      _Stat('总进程', stats?.totalProcesses.toString() ?? '—', Icons.list_alt,
          SysMetricStatus.normal),
      _Stat('运行中', stats?.runningProcesses.toString() ?? '—',
          Icons.play_circle, SysMetricStatus.normal),
      _Stat(
          'CPU 合计',
          '${(stats?.totalCpuUsage ?? 0).toStringAsFixed(1)}%',
          Icons.speed,
          SysMetricStatus.warning),
      _Stat(
          '内存合计',
          stats != null ? _formatMemory(stats.totalMemoryUsage) : '—',
          Icons.memory,
          SysMetricStatus.normal),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.4,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => SysMetricCard(
          label: items[i].label,
          value: items[i].value,
          icon: items[i].icon,
          status: items[i].status,
        ),
      ),
    );
  }

  Widget _buildToolbar(ProcessManagerProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: SysTextField(
              controller: _searchController,
              hint: '搜索进程名 / 用户 / 描述',
              prefixIcon: const Icon(Icons.search, size: 18),
              onChanged: provider.setSearchKeyword,
            ),
          ),
          const SizedBox(width: 12),
          DropdownButton<ProcessSortType>(
            value: provider.sortType,
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(
                  value: ProcessSortType.cpuUsage, child: Text('CPU')),
              DropdownMenuItem(
                  value: ProcessSortType.memoryUsage, child: Text('内存')),
              DropdownMenuItem(
                  value: ProcessSortType.name, child: Text('名称')),
              DropdownMenuItem(
                  value: ProcessSortType.pid, child: Text('PID')),
              DropdownMenuItem(
                  value: ProcessSortType.status, child: Text('状态')),
            ],
            onChanged: (v) {
              if (v != null) provider.setSortType(v);
            },
          ),
          IconButton(
            icon: Icon(provider.isAscending
                ? Icons.arrow_upward
                : Icons.arrow_downward),
            tooltip: '排序方向',
            onPressed: () => provider.setSortType(provider.sortType),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ProcessManagerProvider provider, ColorScheme cs) {
    if (provider.isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => const SysSkeleton(height: 64, borderRadius: 12),
      );
    }
    if (provider.errorMessage.isNotEmpty) {
      return _EmptyState(
        icon: Icons.error_outline,
        title: '加载失败',
        desc: provider.errorMessage,
        action: SysButton(
          label: '重试',
          leadingIcon: const Icon(Icons.refresh),
          onPressed: provider.refreshProcesses,
        ),
      );
    }
    if (provider.processes.isEmpty) {
      return const _EmptyState(
        icon: Icons.search_off,
        title: '未找到进程',
        desc: '尝试调整搜索关键字或刷新列表。',
      );
    }
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: provider.processes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final p = provider.processes[i];
        return GestureDetector(
          onTap: () => provider.analyzeProcess(p.pid),
          behavior: HitTestBehavior.opaque,
          child: SysCard(
            padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(p.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14)),
                        ),
                        SysBadge(
                          label: _statusText(p.status),
                          variant: _statusBadge(p.status),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'PID ${p.pid} · ${p.username} · ${p.description}',
                      style: TextStyle(
                          fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.speed,
                            size: 14, color: cs.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text('CPU ${p.cpuUsage.toStringAsFixed(1)}%',
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 12),
                        Icon(Icons.memory,
                            size: 14, color: cs.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(_formatMemory(p.memoryUsage),
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SysButton(
                variant: SysButtonVariant.destructive,
                size: SysButtonSize.icon,
                leadingIcon: const Icon(Icons.stop_circle),
                onPressed: () => _confirmTerminate(p),
              ),
            ],
          ),
          ),
        );
      },
    ),
    ),
    if (provider.processDetail != null)
      _buildDetailPanel(provider)
    else if (provider.isAnalyzing)
      _buildDetailPlaceholder()
    else if (provider.errorMessage.isNotEmpty)
      _buildDetailError(provider.errorMessage),
    ]);
  }

  // 分析进程进行中的轻量占位（进程风险分析 Requirement）
  Widget _buildDetailPlaceholder() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SysCard(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('正在分析进程风险…', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }

  // 分析进程失败的提示（状态建模：错误态不携带陈旧数据）
  Widget _buildDetailError(String message) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SysCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.error_outline,
                size: 18, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }

  SysBadgeVariant _riskBadgeVariant(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return SysBadgeVariant.info;
      case RiskLevel.medium:
        return SysBadgeVariant.warning;
      case RiskLevel.high:
        return SysBadgeVariant.destructive;
      case RiskLevel.critical:
        return SysBadgeVariant.critical;
    }
  }

  String _riskText(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return '低风险';
      case RiskLevel.medium:
        return '中风险';
      case RiskLevel.high:
        return '高风险';
      case RiskLevel.critical:
        return '严重';
    }
  }

  // 进程详情面板：展示风险评估与依赖（进程风险分析 Requirement）
  Widget _buildDetailPanel(ProcessManagerProvider provider) {
    final detail = provider.processDetail!;
    final risk = detail.riskAssessment;
    final deps = detail.dependencies ?? const [];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SysCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${detail.basicInfo.name} (PID ${detail.basicInfo.pid})',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
                if (risk != null)
                  SysBadge(
                    label: _riskText(risk.riskLevel),
                    variant: _riskBadgeVariant(risk.riskLevel),
                  ),
              ],
            ),
            if (risk != null) ...[
              const SizedBox(height: 8),
              Text('风险评分：${risk.score.toStringAsFixed(0)}/100',
                  style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 6),
              Text(risk.recommendation,
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: risk.factors
                    .map((f) => SysBadge(
                          label: f,
                          variant: SysBadgeVariant.neutral,
                        ))
                    .toList(),
              ),
            ],
            if (deps.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('依赖模块',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              ...deps
                  .take(8)
                  .map((d) => Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          '${d.name}${d.isSigned ? '（已签名）' : ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ))
                  .toList(),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat {
  final String label;
  final String value;
  final IconData icon;
  final SysMetricStatus status;
  const _Stat(this.label, this.value, this.icon, this.status);
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final Widget? action;
  const _EmptyState(
      {required this.icon,
      required this.title,
      required this.desc,
      this.action});

  @override
  Widget build(BuildContext context) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Center(
      child: SysCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: extra.mutedForeground),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(desc, style: TextStyle(fontSize: 13, color: extra.mutedForeground)),
            if (action != null) ...[
              const SizedBox(height: 14),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
