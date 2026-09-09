// 关于页的展示区块组件（应用图标/名称/版本/技术栈/功能概览/版权/链接）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/about/about_dialogs.dart';

/// 应用图标（品牌渐变色块）。
class AboutAppIcon extends StatelessWidget {
  const AboutAppIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Hero(
      tag: 'appIcon',
      child: Semantics(
        identifier: 'about_app_icon',
        child: Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            gradient: extra.brandTripleGradient,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: extra.brand.withValues(alpha: 0.3),
                blurRadius: 25,
                offset: const Offset(0, 15),
              ),
              BoxShadow(
                color: extra.brand2.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.speed, size: 72, color: Colors.white),
              Positioned(
                bottom: 10,
                right: 10,
                child: Semantics(
                  identifier: 'about_verified_badge',
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    child: Icon(Icons.check_circle, size: 20, color: extra.brand),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 应用名称。
class AboutAppName extends StatelessWidget {
  const AboutAppName({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 200,
      child: Text(
        'SysMaster-Pro',
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}

/// 版本与构建日期信息。
class AboutVersionInfo extends StatelessWidget {
  final String appVersion;
  final String buildDate;

  const AboutVersionInfo({
    super.key,
    required this.appVersion,
    required this.buildDate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Semantics(
          identifier: 'about_version_info',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.grey[100],
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                width: 1,
              ),
            ),
            child: Text(
              'Version $appVersion',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Build Date: $buildDate',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
      ],
    );
  }
}

/// 技术栈网格。
class AboutTechStack extends StatelessWidget {
  final String engineVersion;
  final String buildDate;

  const AboutTechStack({
    super.key,
    required this.engineVersion,
    required this.buildDate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = [
      ('开发框架', 'Flutter · Dart'),
      ('目标平台', 'Windows 10 / 11'),
      ('引擎版本', engineVersion),
      ('构建日期', buildDate),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[800] : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.$1,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.grey[400] : Colors.grey[500],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.$2,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// 功能概览区块。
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