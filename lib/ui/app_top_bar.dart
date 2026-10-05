// lib/ui/app_top_bar.dart v1.8.154
// Windows 11 Fluent 风格顶栏（品牌 / 命令搜索 / 模式切换 / 主题 / 一键体检）。

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/app_prefs.dart';

class AppTopBar extends StatelessWidget {
  final bool isDark;
  final UiMode uiMode;
  final AppThemeMode themeMode;
  final String appVersion;
  final VoidCallback onOpenCommandPalette;
  final VoidCallback onQuickOptimize;
  final ValueChanged<UiMode> onUiModeChanged;
  final ValueChanged<AppThemeMode> onThemeChanged;

  const AppTopBar({
    super.key,
    required this.isDark,
    required this.uiMode,
    required this.themeMode,
    required this.appVersion,
    required this.onOpenCommandPalette,
    required this.onQuickOptimize,
    required this.onUiModeChanged,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isExpert = uiMode == UiMode.expert;
    return Container(
      height: 44.0,
      padding: const EdgeInsets.symmetric(horizontal: 14.0),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        border: Border(
          bottom: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5.0),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(6.0),
            ),
            child: const Icon(Icons.shield, size: 14.0, color: Colors.white),
          ),
          const SizedBox(width: 10.0),
          const Text('SysMaster', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0, letterSpacing: -0.2)),
          const Text(' Pro', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0, color: AppTheme.primaryLight)),
          const SizedBox(width: 8.0),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(4.0),
            ),
            child: Text(appVersion, style: const TextStyle(fontSize: 10.0, fontFamily: 'monospace')),
          ),
          const SizedBox(width: 14.0),
          InkWell(
            onTap: onOpenCommandPalette,
            borderRadius: BorderRadius.circular(6.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(6.0),
                border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 13.0, color: Colors.grey),
                  const SizedBox(width: 6.0),
                  Text('快捷搜索 (Ctrl+K)...', style: TextStyle(fontSize: 11.0, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted)),
                ],
              ),
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: () {
              final next = uiMode == UiMode.simple ? UiMode.expert : UiMode.simple;
              onUiModeChanged(next);
            },
            borderRadius: BorderRadius.circular(6.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
              decoration: BoxDecoration(
                color: isExpert ? AppTheme.primaryBlue.withValues(alpha: 0.15) : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04)),
                borderRadius: BorderRadius.circular(6.0),
                border: Border.all(color: isExpert ? AppTheme.primaryLight.withValues(alpha: 0.4) : Colors.transparent),
              ),
              child: Row(
                children: [
                  Icon(isExpert ? Icons.precision_manufacturing : Icons.speed, size: 14.0, color: isExpert ? AppTheme.primaryLight : null),
                  const SizedBox(width: 6.0),
                  Text(
                    isExpert ? '专家模式 (全功能)' : '极简模式 (核心)',
                    style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: isExpert ? AppTheme.primaryLight : null),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          IconButton(
            icon: Icon(
              themeMode == AppThemeMode.dark ? Icons.dark_mode : (themeMode == AppThemeMode.light ? Icons.light_mode : Icons.contrast),
              size: 16.0,
            ),
            tooltip: '切换主题外观 (深色/浅色/高对比)',
            onPressed: () {
              if (themeMode == AppThemeMode.dark) {
                onThemeChanged(AppThemeMode.light);
              } else if (themeMode == AppThemeMode.light) {
                onThemeChanged(AppThemeMode.highContrast);
              } else {
                onThemeChanged(AppThemeMode.dark);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.bolt, size: 16.0, color: AppTheme.warningAmber),
            tooltip: '一键系统体检 (Ctrl+Shift+O)',
            onPressed: onQuickOptimize,
          ),
        ],
      ),
    );
  }
}
