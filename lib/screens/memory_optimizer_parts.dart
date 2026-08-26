// lib/screens/memory_optimizer_parts.dart v1.8.50
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/services/system/memory_cleanup_service.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart' show CleanupLevel;
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 内存回收卡片：基于 PowerShell P/Invoke 的真实工作集回收。
/// deep=false 仅回收当前应用进程；deep=true 遍历全部可访问进程（深度模式）。
class MemoryReclaimCard extends StatefulWidget {
  final VoidCallback onReclaimed;
  const MemoryReclaimCard({super.key, required this.onReclaimed});

  @override
  State<MemoryReclaimCard> createState() => _MemoryReclaimCardState();
}

class _MemoryReclaimCardState extends State<MemoryReclaimCard> {
  bool _deep = false;
  bool _running = false;
  String? _resultText;

  Future<void> _run() async {
    setState(() {
      _running = true;
      _resultText = null;
    });
    final loc = AppLocalizations.of(context)!;
    try {
      final res = await MemoryCleanupService().reclaimMemory(deep: _deep);
      if (!mounted) return;
      setState(() {
        _resultText = res.success
            ? '${loc.success}: ${MemoryUsage.formatSize(res.freedBytes)}'
            : loc.operationFailed;
      });
      widget.onReclaimed();
      if (res.success) {
        SysToast.show(context, _resultText!, type: SysToastType.success);
      } else {
        SysToast.show(context, _resultText!, type: SysToastType.error);
      }
    } on Exception catch (_) {
      if (mounted) {
        setState(() => _resultText = loc.operationFailed);
        SysToast.show(context, loc.operationFailed, type: SysToastType.error);
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.memoryOptimizer,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(loc.deepCleanup)),
                Switch(
                  value: _deep,
                  onChanged: _running ? null : (v) => setState(() => _deep = v),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SysButton(
              label: loc.releaseMemory,
              variant: SysButtonVariant.primary,
              enabled: !_running,
              onPressed: _running ? null : _run,
            ),
            if (_resultText != null) ...[
              const SizedBox(height: 8),
              Text(
                _resultText!,
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 系统维护卡片：保留的现有命令集（flushdns / ProcessIdleTasks 等）。
class MemoryMaintenanceCard extends StatefulWidget {
  final VoidCallback onDone;
  const MemoryMaintenanceCard({super.key, required this.onDone});

  @override
  State<MemoryMaintenanceCard> createState() => _MemoryMaintenanceCardState();
}

class _MemoryMaintenanceCardState extends State<MemoryMaintenanceCard> {
  bool _running = false;

  Future<void> _run() async {
    setState(() => _running = true);
    final loc = AppLocalizations.of(context)!;
    try {
      final res = await MemoryCleanupService().cleanupMemory(
        CleanupLevel.light,
      );
      widget.onDone();
      if (!mounted) return;
      SysToast.show(
        context,
        res.success ? loc.success : loc.operationFailed,
        type: res.success ? SysToastType.success : SysToastType.error,
      );
    } on Exception catch (_) {
      if (mounted) {
        SysToast.show(context, loc.operationFailed, type: SysToastType.error);
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.systemMaintenance,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(loc.systemMaintenanceDesc),
            const SizedBox(height: 8),
            SysButton(
              label: loc.startCleanup,
              variant: SysButtonVariant.outline,
              enabled: !_running,
              onPressed: _running ? null : _run,
            ),
          ],
        ),
      ),
    );
  }
}
