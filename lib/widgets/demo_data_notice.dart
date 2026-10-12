// 「本区块数据为演示数据」的显式提示条
// path: lib/widgets/demo_data_notice.dart v1.8.159
//
// ## 为什么需要这个组件
//
// 本项目治理「编造数据」的核心手段不是「把所有数据都接成真的」——有些数据
// 确实**没有可靠来源**（如按应用归集的网络流量，Windows 性能计数器只到
// 网卡级），强行编造才是缺陷——而是**让未接入的数据在界面上可见**。
//
// 仅在文档或工具提示里说明「这是演示数据」是不够的：用户看的是界面。
// 一个未被标注的演示列表，用户会默认它是实测值，并据此做判断
//（本项目中「进程列表接了真实 killPid」与「连接表用于判断可疑外联」
// 都已造成过真实的安全后果）。
//
// 故凡是仍为种子数据的列表区块，**必须**在本组件包裹下列表。
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 演示数据提示条。
class DemoDataNotice extends StatelessWidget {
  /// 具体说明：哪些数据是演示的、为什么没有接真实来源。
  final String message;

  const DemoDataNotice(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.warningAmber.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.warningAmber.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 15, color: AppTheme.warningAmber),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}