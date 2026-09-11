// 关于页·标识区块：应用图标/名称/版本信息/技术栈。
part of 'about_sections.dart';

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
