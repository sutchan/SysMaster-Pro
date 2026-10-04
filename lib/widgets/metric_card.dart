// lib/widgets/metric_card.dart v1.8.149
// 指标卡：标题 + 徽章 + 大号数值 + 进度条 + 内嵌趋势线。
// DashboardScreen 的核心展示单元。
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';
import 'status_badge.dart';
import 'sparkline.dart';

/// 单个资源指标卡（CPU / 内存 / GPU / 网络等通用形态）。
class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final String subtext;
  final double progress;
  final IconData icon;
  final Color color;
  final String statusText;

  /// 非空时在卡片右下角渲染迷你趋势线。
  final List<double>? sparklineData;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.subtext,
    required this.progress,
    required this.icon,
    required this.color,
    required this.statusText,
    this.sparklineData,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;

    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(muted),
          const SizedBox(height: 12),
          _valueRow(muted),
          const SizedBox(height: 8),
          _progressBar(isDark),
          const SizedBox(height: 8),
          _footer(muted),
        ],
      ),
    );
  }

  /// 顶部：图标 + 标题 + 状态徽章
  Widget _header(Color muted) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: muted,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        StatusBadge(text: statusText, color: color),
      ],
    );
  }

  /// 中部：大号数值 + 单位（基线对齐）
  Widget _valueRow(Color muted) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(width: 4),
        Text(
          unit,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: muted,
          ),
        ),
      ],
    );
  }

  /// 进度条：外层圆角裁剪避免进度条圆角溢出
  Widget _progressBar(bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0).toDouble(),
        backgroundColor: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.06),
        valueColor: AlwaysStoppedAnimation<Color>(color),
        minHeight: 6.0,
      ),
    );
  }

  /// 底部：补充说明 + 可选迷你趋势线
  Widget _footer(Color muted) {
    final hasSparkline = sparklineData != null && sparklineData!.isNotEmpty;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            subtext,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: muted,
              fontFamily: 'monospace',
            ),
          ),
        ),
        if (hasSparkline)
          SizedBox(
            width: 54.0,
            height: 14.0,
            child: CustomPaint(
              painter: MiniSparklinePainter(data: sparklineData!, color: color),
            ),
          ),
      ],
    );
  }
}
