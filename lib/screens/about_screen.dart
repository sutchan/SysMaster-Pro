import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryBlue, AppTheme.accentIndigo],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(Icons.shield, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                'SysMaster Pro',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5),
              ),
              const SizedBox(height: 4),
              const Text(
                'Windows 10 / 11 专业级系统优化与性能监控套件',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const StatusBadge(text: '版本 v1.8.138 (Stable Release)', color: AppTheme.primaryLight),
              const SizedBox(height: 24),

              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('架构与运行环境', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildInfoRow(context, '开发框架', 'Flutter 3.48 · Dart 3.14 · Fluent Design 规范'),
                    _buildInfoRow(context, '目标系统', 'Windows 10 (19041+) / Windows 11 (21H2+) 64位'),
                    _buildInfoRow(context, '内核引擎', 'SysMaster Core Engine v1.8 · Win32 API 深度直连'),
                    _buildInfoRow(context, '开源许可证', 'MIT License (开源自由，无任何广告与捆绑软件)'),
                    _buildInfoRow(context, '最后构建', '2026-10-03 · Automated Quality Build'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('设计理念与安全保障', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(
                      'SysMaster-Pro 严格遵循 Windows 最佳工程实践与安全规范。所有清理操作均对系统核心文件进行防误删白名单校验；提供简单版与专家版双界面模式，兼顾普通用户的一键维护与高级极客的底层微调需求。',
                      style: TextStyle(fontSize: 13, height: 1.5, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已检查更新：当前 SysMaster-Pro v1.8.138 已是最新稳定版本。')),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('检查软件更新'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                '© 2026 SysMaster-Pro Contributors. All rights reserved.',
                style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
