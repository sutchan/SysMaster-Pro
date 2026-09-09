// 进程详情区组件：详情面板、分析占位与错误提示。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 进程详情面板：展示风险评估与依赖。
class ProcessDetailPanel extends StatelessWidget {
  /// 进程详情数据。
  final ProcessDetail detail;

  const ProcessDetailPanel({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final risk = detail.riskAssessment;
    final deps = detail.dependencies ?? const [];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SysCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${detail.basicInfo.name} (PID ${detail.basicInfo.pid})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (risk != null)
                  SysBadge(
                    label: riskText(risk.riskLevel),
                    variant: riskBadgeVariant(risk.riskLevel),
                  ),
              ],
            ),
            if (risk != null) ...[
              const SizedBox(height: 8),
              Text(
                '风险评分：${risk.score.toStringAsFixed(0)}/100',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(risk.recommendation, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: risk.factors
                    .map(
                      (f) => SysBadge(
                        label: f,
                        variant: SysBadgeVariant.neutral,
                      ),
                    )
                    .toList(),
              ),
            ],
            if (deps.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                '依赖模块',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              ...deps
                  .take(8)
                  .map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '${d.name}${d.isSigned ? '（已签名）' : ''}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 分析进程进行中的轻量占位。
class ProcessDetailPlaceholder extends StatelessWidget {
  const ProcessDetailPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SysCard(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('正在分析进程风险…', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

/// 分析进程失败的提示。
class ProcessDetailError extends StatelessWidget {
  /// 错误文案。
  final String message;

  const ProcessDetailError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SysCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              size: 18,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

// 获取风险等级徽章变体
SysBadgeVariant riskBadgeVariant(RiskLevel level) {
  switch (level) {
    case RiskLevel.low:
      return SysBadgeVariant.info;
    case RiskLevel.medium:
      return SysBadgeVariant.warning;
    case RiskLevel.high:
      return SysBadgeVariant.destructive;
    case RiskLevel.critical:
      return SysBadgeVariant.critical;
  }
}

// 获取风险等级文案
String riskText(RiskLevel level) {
  switch (level) {
    case RiskLevel.low:
      return '低风险';
    case RiskLevel.medium:
      return '中风险';
    case RiskLevel.high:
      return '高风险';
    case RiskLevel.critical:
      return '严重';
  }
}