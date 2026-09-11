// 关于页·信息区块：功能概览/版权/链接。
part of 'about_sections.dart';

class AboutFeatureOverview extends StatelessWidget {
  const AboutFeatureOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: extra.brand.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: extra.brand.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '功能概览',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: extra.brand,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '实时性能监控、内存清理、磁盘分析、系统优化、进程管理、启动项管理、网络监控、计划任务与日志管理，支持简单版与专家版两种界面模式。',
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: isDark ? Colors.grey[300] : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}

/// 版权信息。
class AboutCopyright extends StatelessWidget {
  const AboutCopyright({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(
          '\u00A9 2026 SysMaster-Pro',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Built with Flutter Technology',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Improve system performance, ensure system security',
          style: TextStyle(
            fontSize: 14,
            fontStyle: FontStyle.italic,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
      ],
    );
  }
}

/// 页脚链接（隐私/条款/反馈）。
class AboutLinks extends StatelessWidget {
  const AboutLinks({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _linkButton(context, 'Privacy Policy', () => showPrivacyPolicyDialog(context)),
        const SizedBox(width: 24),
        _linkButton(context, 'Terms of Service', () => showTermsOfServiceDialog(context)),
        const SizedBox(width: 24),
        _linkButton(context, 'Feedback', () => showFeedbackDialog(context)),
      ],
    );
  }

  Widget _linkButton(BuildContext context, String text, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
