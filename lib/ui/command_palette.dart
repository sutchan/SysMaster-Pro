// lib/ui/command_palette.dart v1.8.154
// 全局命令面板（Ctrl+K）弹窗，按指令关键词路由到各功能入口。

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

void openCommandPalette(
  BuildContext context, {
  required VoidCallback onQuickOptimize,
  required VoidCallback onNavigateCleaner,
  required VoidCallback onNavigateProcess,
  required VoidCallback onNavigateStartup,
  required VoidCallback onNavigateNetwork,
  required VoidCallback onTrimMemory,
}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      contentPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: '输入指令快速执行 (如: 清理, 体检, 加速, 测速)...',
                prefixIcon: const Icon(Icons.search, size: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onSubmitted: (val) {
                Navigator.pop(ctx);
                if (val.contains('体检') || val.contains('优化')) {
                  onQuickOptimize();
                } else if (val.contains('清理') || val.contains('瘦身')) {
                  onNavigateCleaner();
                } else if (val.contains('进程') || val.contains('杀')) {
                  onNavigateProcess();
                } else if (val.contains('开机') || val.contains('自启')) {
                  onNavigateStartup();
                } else if (val.contains('网络') || val.contains('测速')) {
                  onNavigateNetwork();
                }
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.bolt, size: 14, color: AppTheme.warningAmber),
                  label: const Text('一键系统体检'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onQuickOptimize();
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.cleaning_services, size: 14, color: AppTheme.accentCyan),
                  label: const Text('前往 C 盘清理'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onNavigateCleaner();
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.memory, size: 14, color: AppTheme.accentIndigo),
                  label: const Text('立即整理内存'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onTrimMemory();
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.network_check, size: 14, color: AppTheme.successGreen),
                  label: const Text('网络延迟测速'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onNavigateNetwork();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
