// 「尚未接入真实实现」的能力警示条
// path: lib/widgets/unwired_feature_notice.dart v1.8.159
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 「以下控件尚未接入真实实现」警示条。
///
/// ## 使用场景
///
/// 界面上存在**看起来可用、实际不产生任何效果**的控件时，必须用本组件
/// 如实说明。典型三类：
///
/// 1. **死开关**：值在State 与控件之间来回传递，却无任何消费点
///    （设置页的「开机自启」未写注册表、「最小化到托盘」未挂托盘能力）；
/// 2. **仅内存态的操作**：只改内存态标记、不写系统（启动项禁用不写
///    注册表，重启即失效）；
/// 3. **未接入的只读能力**：数据源不存在或不完整。
///
/// 这与本项目治理的「虚假成功提示」同源：**UI 断言了一个不存在的后果**。
/// 差别在于虚假成功提示发生在「操作完成」之后，而本组件处理的是
/// 「操作本身就不存在」——后者更隐蔽，因为用户拨动开关会得到
/// 「设置已生效」的合理错觉。
///
/// 刻意**不隐藏或禁用**这些控件：它们是产品入口，保留可维持既有视觉
/// 契约与后续接入位点；只把「不生效」这件事如实说出来。
class UnwiredFeatureNotice extends StatelessWidget {
  /// 小标题，如「以下三个开关尚未接入真实实现」。
  final String title;

  /// 具体说明：为什么没生效、会有什么后果。
  final String detail;

  const UnwiredFeatureNotice({
    super.key,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.warningAmber.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.warningAmber.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 18, color: AppTheme.warningAmber),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold, color: muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: TextStyle(fontSize: 12, height: 1.5, color: muted),
          ),
        ],
      ),
    );
  }
}