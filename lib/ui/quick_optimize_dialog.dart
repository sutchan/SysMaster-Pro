// lib/ui/quick_optimize_dialog.dart v1.8.160
// 一键体检进度弹窗，delay 后关闭并回调 onComplete 让 Shell 落地状态变更。

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// 本轮审查修复：**虚假进度**。
// 旧实现展示一个 1.4s 的进度条，并逐行列出「1. 正在深度整理待机列表物理内存
// ... 2. 正在清除临时文件与浏览器缓存... 3. 正在微调 CPU 线程与服务调度
// 优先级...」，但整个弹窗**没有任何系统调用**——`Future.delayed(1400ms)`
// 转完圈就pop 并回调 onComplete。三行文案逐条声称正在执行真实动作，
// 且第2/3 项（清缓存、调线程优先级）**至今未接入任何实现**。
// 现改为如实说明这是本地体检流程，不展示虚假的分步执行动画。
//
// ⚠️ v1.8.160：下面第 2 条曾写成「触发一次真实的内存工作集回收」，
// 而 [onComplete] 的旧实现**只弹文案、根本没调内存整理**——
// 即「如实说明」本身也是假的。现 [_MainShellState._quickOptimize] 已
// 真正调用 `_handleTrimMemory`，该条描述才成立。
// **纪律**：把假文案改成「如实说明」之后，必须核对被说明的那件事**真的做了**。
void showQuickOptimizeDialog(BuildContext context, {required VoidCallback onComplete}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.bolt, color: AppTheme.warningAmber),
          SizedBox(width: 8),
          Text('系统体检流程进行中'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('正在汇总应用内已采集的指标与维护记录...'),
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
          const SizedBox(height: 12),
          // 如实列出「本次会做什么」。真实执行的只有内存整理（由Shell 的
          // onComplete链路触发），其余优化项尚未接入，故不在此承诺。
          const Text('1. 汇总本次会话的维护动作执行结果...',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const Text('2. 触发一次真实的内存工作集回收...',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const Text('3. 标注尚未接入真实实现的优化项...',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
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
