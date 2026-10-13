// lib/widgets/health_score_dial.dart v1.8.161
// 系统健康分仪表盘：环形进度 + 分值 + 状态徽章 + 一键体检入口。
// DashboardScreen 顶部使用。
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';
import 'status_badge.dart';

/// 健康分仪表盘。分值 ≥85 绿 / ≥65 琥珀 / 其余玫瑰红。
class HealthScoreDial extends StatelessWidget {
  final int score;

  /// T-21：健康分是否为**实测值**。
  ///
  /// 为 false 时 [score] 应传 0（仅用于避免绘制进度环），本组件会把
  /// 环显示为灰色并在中心渲染「--」，而不是把 0 渲染成「健康分 0」。
  /// 缺少这个开关时，`0` 会被 `scoreColor` 判为玫瑰红并显示为「0分」，
  /// 用户会以为系统健康度实测为 0——这与 T-21 要修的编造数据同类。
  final bool isMeasured;

  final String title;
  final String subtitle;
  final VoidCallback onScan;

  const HealthScoreDial({
    super.key,
    required this.score,
    required this.isMeasured,
    required this.title,
    required this.subtitle,
    required this.onScan,
  });

  /// 分值对应的语义色。**必须在 [build] 上下文中调用**（需读取主题）。
  ///
  /// 未测得时返回中性灰而非红色：把「没测到」渲染成红色「0 分」会让用户
  /// 以为系统健康度实测为 0，属编造结论。
  Color scoreColor(Brightness brightness) {
    if (!isMeasured) {
      return brightness == Brightness.dark
          ? AppTheme.darkTextMuted
          : AppTheme.lightTextMuted;
    }
    if (score >= 85) return AppTheme.successGreen;
    if (score >= 65) return AppTheme.warningAmber;
    return AppTheme.dangerRose;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final dialProgress =
        isMeasured ? (score / 100.0).clamp(0.0, 1.0).toDouble() : 0.0;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _dial(dialProgress, isDark),
          const SizedBox(width: 20),
          Expanded(child: _detail(context, muted)),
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
            valueColor: AlwaysStoppedAnimation<Color>(scoreColor(isDark ? Brightness.dark : Brightness.light)),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              // 未测得时显示「--」而非 0，避免把「无数据」误读为「健康分 0」。
              isMeasured ? '$score' : '--',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: scoreColor(isDark ? Brightness.dark : Brightness.light),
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
  ///
  /// [context] 由 [build] 传入：徽章颜色需读主题亮度，而本方法自身
  /// 没有 BuildContext 作用域（曾因直接引用 context 报 undefined_identifier）。
  Widget _detail(BuildContext context, Color muted) {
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
            StatusBadge(
              text: _statusText,
              color: scoreColor(Theme.of(context).brightness),
            ),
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
  /// 状态徽章文案。未测得时**不得**落入「需要维护」——
  /// 那会把「没有数据」渲染成「你的系统需要维护」，是编造结论。
  String get _statusText {
    if (!isMeasured) return '未测得';
    if (score >= 85) return '状态优异';
    if (score >= 65) return '建议优化';
    return '需要维护';
  }
}
