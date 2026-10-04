// lib/widgets/health_score_dial.dart v1.8.149
// 系统健康分仪表盘：环形进度 + 分值 + 状态徽章 + 一键体检入口。
// DashboardScreen 顶部使用。
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';
import 'status_badge.dart';

/// 健康分仪表盘。分值 ≥85 绿 / ≥65 琥珀 / 其余玫瑰红。
class HealthScoreDial extends StatelessWidget {
  final int score;
  final String title;
  final String subtitle;
  final VoidCallback onScan;

  const HealthScoreDial({
    super.key,
    required this.score,
    required this.title,
    required this.subtitle,
    required this.onScan,
  });

  /// 分值对应的语义色。
  Color get scoreColor {
    if (score >= 85) return AppTheme.successGreen;
    if (score >= 65) return AppTheme.warningAmber;
    return AppTheme.dangerRose;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final dialProgress = (score / 100.0).clamp(0.0, 1.0).toDouble();

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _dial(dialProgress, isDark),
          const SizedBox(width: 20),
          Expanded(child: _detail(muted)),
        ],
      ),
    );
  }

  /// 左侧环形刻度：进度环 + 居中分值与「健康分」标签
  Widget _dial(double dialProgress, bool isDark) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 96.0,
          height: 96.0,
          child: CircularProgressIndicator(
            value: dialProgress,
            strokeWidth: 8.0,
            backgroundColor: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
            valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$score',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: scoreColor,
                fontFamily: 'monospace',
              ),
            ),
            Text(
              '健康分',
              style: TextStyle(
                fontSize: 10,
                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 右侧详情：标题 + 状态徽章 + 说明 + 一键体检按钮
  Widget _detail(Color muted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(text: _statusText, color: scoreColor),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(fontSize: 13, color: muted, height: 1.4),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: onScan,
              icon: const Icon(Icons.bolt, size: 16),
              label: const Text('一键全面体检与优化'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 分值对应的状态文案。
  String get _statusText {
    if (score >= 85) return '状态优异';
    if (score >= 65) return '建议优化';
    return '需要维护';
  }
}
