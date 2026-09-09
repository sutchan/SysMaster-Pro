// 进程管理页面（瘦壳）：保留交互编排，展示逻辑下沉到
// lib/widgets/process_manager/ 下的各组件。
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/providers/process_manager_provider.dart';
import 'package:sysmaster_pro/widgets/process_manager/process_detail_panel.dart';
import 'package:sysmaster_pro/widgets/process_manager/process_stats_bar.dart';
import 'package:sysmaster_pro/widgets/process_manager/process_table.dart';
import 'package:sysmaster_pro/widgets/process_manager/process_toolbar.dart';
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
      Provider.of<ProcessManagerProvider>(
        context,
        listen: false,
      ).loadProcesses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmTerminate(ProcessInfo p) async {
    final confirmed = await showSysConfirm(
      context: context,
      title: '终止进程',
      message:
          '确定要终止进程「${p.name}」（PID ${p.pid}）吗？\n'
          '该操作不可撤销，可能导致相关程序异常退出。',
      confirmLabel: '终止',
      cancelLabel: '取消',
      destructive: true,
    );
    if (confirmed != true) return;
    if (!mounted) return;
    final provider = Provider.of<ProcessManagerProvider>(
      context,
      listen: false,
    );
    final ok = await provider.terminateProcess(p.pid, true);
    if (!mounted) return;
    SysToast.show(
      context,
      ok ? '已终止进程 ${p.name}' : provider.errorMessage,
      type: ok ? SysToastType.success : SysToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProcessManagerProvider>(context);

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
                    SysToast.show(
                      context,
                      '正在刷新进程列表…',
                      type: SysToastType.info,
                    );
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          ProcessStatsBar(stats: provider.resourceStats),
          ProcessToolbar(
            controller: _searchController,
            sortType: provider.sortType,
            isAscending: provider.isAscending,
            onSearchChanged: provider.setSearchKeyword,
            onSortChanged: provider.setSortType,
          ),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildBody(ProcessManagerProvider provider) {
    if (provider.isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => const SysSkeleton(height: 64, borderRadius: 12),
      );
    }
    if (provider.errorMessage.isNotEmpty) {
      return SysEmptyState(
        icon: Icons.error_outline,
        title: '加载失败',
        description: provider.errorMessage,
        actionLabel: '重试',
        onAction: provider.refreshProcesses,
      );
    }
    if (provider.processes.isEmpty) {
      return const SysEmptyState(
        icon: Icons.search_off,
        title: '未找到进程',
        description: '尝试调整搜索关键字或刷新列表。',
      );
    }
    return Column(
      children: [
        Expanded(
          child: ProcessTable(
            processes: provider.processes,
            onAnalyze: provider.analyzeProcess,
            onTerminate: _confirmTerminate,
          ),
        ),
        if (provider.processDetail != null)
          ProcessDetailPanel(detail: provider.processDetail!)
        else if (provider.isAnalyzing)
          const ProcessDetailPlaceholder()
        else if (provider.errorMessage.isNotEmpty)
          ProcessDetailError(message: provider.errorMessage),
      ],
    );
  }
}