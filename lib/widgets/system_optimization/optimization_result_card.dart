// 优化结果汇总卡片：展示一键优化后的健康分/空间/开机提升。
import 'package:flutter/material.dart';

/// 系统优化结果汇总卡片。
class OptimizationResultCard extends StatelessWidget {
  /// 健康分提升数值。
  final int scoreGain;
  /// 释放空间文案（如 "2.8 GB"）。
  final String spaceFreed;
  /// 开机时间缩短文案（如 "-14s"）。
  final String bootTimeReduced;
  /// 关闭卡片回调。
  final VoidCallback onDismiss;

  const OptimizationResultCard({
    super.key,
    required this.scoreGain,
    required this.spaceFreed,
    required this.bootTimeReduced,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF22C55E),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '优化完成',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '共应用推荐优化项，系统健康分已提升',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: onDismiss,
                tooltip: '关闭',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ResultStat(
                  value: '+$scoreGain',
                  label: '健康分提升',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultStat(value: spaceFreed, label: '释放空间'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultStat(value: bootTimeReduced, label: '开机时间缩短'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '优化项：启动项禁用 5 个 · 服务优化 2 项 · 缓存清理 1 项 · 视觉效果调整 1 项',
            style: TextStyle(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String value;
  final String label;

  const _ResultStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}