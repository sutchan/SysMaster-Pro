// lib/ui/quick_optimize_dialog.dart v1.8.154
// 一键全面优化进度弹窗，delay 后关闭并回调 onComplete 让 Shell 落地状态变更。

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

void showQuickOptimizeDialog(BuildContext context, {required VoidCallback onComplete}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.bolt, color: AppTheme.warningAmber),
          SizedBox(width: 8),
          Text('一键系统全面优化进行中'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('正在自动执行核心加速与空间释放流程...'),
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
          const SizedBox(height: 12),
          const Text('1. 正在深度整理待机列表物理内存...', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const Text('2. 正在清除临时文件与浏览器缓存...', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const Text('3. 正在微调 CPU 线程与服务调度优先级...', style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    ),
  );

  final navigator = Navigator.of(context);
  Future.delayed(const Duration(milliseconds: 1400), () {
    if (navigator.canPop()) {
      navigator.pop();
    }
    onComplete();
  });
}
