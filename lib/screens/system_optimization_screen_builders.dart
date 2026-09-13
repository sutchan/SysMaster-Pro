// 系统优化页·内容构建组：错误条与主内容区构建。
part of 'system_optimization_screen.dart';

extension _SystemOptimizationBuilders on _SystemOptimizationScreenState {
  // 错误态
  Widget _buildError(BuildContext context, AppLocalizations loc) {
    return Center(
      child: SysCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              '${loc.error}: $_error',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 14),
            SysButton(
              label: loc.refresh,
              leadingIcon: const Icon(Icons.refresh),
              onPressed: _load,
            ),
          ],
        ),
      ),
    );
  }

  // 优化结果 + 建议列表
  Widget _buildContent(BuildContext context, AppLocalizations loc) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_optimizeResult != null)
          OptimizationResultCard(
            scoreGain: _optimizeResult!.scoreGain,
            spaceFreed: _optimizeResult!.spaceFreed,
            bootTimeReduced: _optimizeResult!.bootTimeReduced,
            onDismiss: () => refreshState(() => _optimizeResult = null),
          ),
        if (_optimizeResult != null) const SizedBox(height: 16),
        if (_suggestions.isEmpty)
          Center(
            child: SysCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_outline, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    loc.noData,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          )
        else
          ..._suggestions.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OptimizationSuggestionCard(
                title: s.title,
                description: s.description,
                impactLevel: s.impactLevel,
                isApplied: s.isApplied,
                enabled: !(_optimizing || s.isApplied),
                onApply: s.isApplied ? null : () => _applyOne(s.id),
              ),
            ),
          ),
      ],
    );
  }
}
