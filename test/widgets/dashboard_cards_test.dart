// 仪表盘卡片 Widget 测试（T-15）
// 覆盖 MetricCard 与 HealthScoreDial 的渲染契约、边界取值与交互回调。
// 两者为无状态展示型组件，不依赖平台通道；实际执行结果以 CI 为准。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/system_models.dart';
import 'package:sysmaster_pro/utils/format.dart';
import 'package:sysmaster_pro/widgets/fluent_widgets.dart';

/// 以 Material 祖先包裹组件（依赖 Theme.of 与 Material 控件）。
Widget wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

Widget buildMetricCard({List<double>? sparkline, double progress = 0.45}) {
  return MetricCard(
    title: 'CPU 使用率',
    value: '45.2',
    unit: '%',
    subtext: '12C / 20T · 62°C',
    progress: progress,
    icon: Icons.memory,
    color: Colors.blue,
    statusText: '正常',
    sparklineData: sparkline,
  );
}

Widget buildDial(int score, {VoidCallback? onScan, bool isMeasured = true}) {
  return HealthScoreDial(
    score: score,
    isMeasured: isMeasured,
    title: '系统健康分',
    subtitle: '综合 CPU / 内存 / 磁盘评估',
    onScan: onScan ?? () {},
  );
}

/// 精确定位趋势线：Material 内部也可能存在其他 CustomPaint，故按 painter 类型匹配。
final Finder sparklineFinder = find.byWidgetPredicate(
  (Widget w) => w is CustomPaint && w.painter is MiniSparklinePainter,
);

void main() {
  group('MetricCard', () {
    testWidgets('渲染标题 / 数值 / 单位 / 副文本 / 状态 / 图标',
        (WidgetTester tester) async {
      await tester.pumpWidget(wrap(buildMetricCard()));
      expect(find.text('CPU 使用率'), findsOneWidget);
      expect(find.text('45.2'), findsOneWidget);
      expect(find.text('%'), findsOneWidget);
      expect(find.text('12C / 20T · 62°C'), findsOneWidget);
      expect(find.text('正常'), findsOneWidget);
      expect(find.byIcon(Icons.memory), findsOneWidget);
    });

    testWidgets('sparkline 为 null / 空列表时不绘制趋势线',
        (WidgetTester tester) async {
      await tester.pumpWidget(wrap(buildMetricCard()));
      expect(sparklineFinder, findsNothing);
      await tester.pumpWidget(wrap(buildMetricCard(sparkline: <double>[])));
      expect(sparklineFinder, findsNothing);
    });

    testWidgets('sparkline 非空时渲染趋势线', (WidgetTester tester) async {
      await tester.pumpWidget(wrap(buildMetricCard(sparkline: <double>[10, 40, 80])));
      expect(sparklineFinder, findsOneWidget);
    });

    testWidgets('progress 越界值被 clamp 且不抛异常', (WidgetTester tester) async {
      for (final double value in <double>[-1.0, 0.0, 1.0, 2.5]) {
        await tester.pumpWidget(wrap(buildMetricCard(progress: value)));
        final LinearProgressIndicator bar =
            tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
        expect(bar.value, inInclusiveRange(0.0, 1.0));
      }
    });
  });

  group('HealthScoreDial 分值语义', () {
    testWidgets('≥85 → 状态优异；65~84 → 建议优化；<65 → 需要维护',
        (WidgetTester tester) async {
      for (final (int score, String label) in <(int, String)>[
        (85, '状态优异'),
        (100, '状态优异'),
        (65, '建议优化'),
        (84, '建议优化'),
        (64, '需要维护'),
        (0, '需要维护'),
      ]) {
        await tester.pumpWidget(wrap(buildDial(score)));
        expect(find.text(label), findsOneWidget, reason: '分值 $score 应显示「$label」');
      }
    });

    testWidgets('渲染分值数字、标签与标题', (WidgetTester tester) async {
      await tester.pumpWidget(wrap(buildDial(72)));
      expect(find.text('72'), findsOneWidget);
      expect(find.text('健康分'), findsOneWidget);
      expect(find.text('系统健康分'), findsOneWidget);
      expect(find.text('综合 CPU / 内存 / 磁盘评估'), findsOneWidget);
    });

    testWidgets('点击体检按钮触发 onScan', (WidgetTester tester) async {
      int scans = 0;
      await tester.pumpWidget(wrap(buildDial(90, onScan: () => scans++)));
      expect(find.text('一键全面体检与优化'), findsOneWidget);
      await tester.tap(find.text('一键全面体检与优化'));
      await tester.pump();
      expect(scans, 1);
    });

    // T-21 回归防护：健康分不可测时，**不得**渲染成「0分 / 需要维护」。
    // 那会把「没有数据」说成「系统健康度实测为 0，需要维护」，
    // 与本项目治理的「虚假成功/编造数据」属同一类缺陷。
    testWidgets('未测得时显示「--」与「未测得」，不谎报为 0 分 / 需要维护',
        (WidgetTester tester) async {
      await tester.pumpWidget(wrap(buildDial(0, isMeasured: false)));
      expect(find.text('--'), findsOneWidget);
      expect(find.text('未测得'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(find.text('需要维护'), findsNothing);
      expect(find.text('状态优异'), findsNothing);
    });
  });

  group('SystemMetric 可空字段（T-21 契约）', () {
    test('unavailable 快照全字段为 null', () {
      final m = SystemMetric.unavailable;
      expect(m.cpuPercent, isNull);
      expect(m.ramPercent, isNull);
      expect(m.diskFreeGB, isNull);
      expect(m.healthScore, isNull);
      expect(m.cpuCoreUsages, isEmpty);
    });

    test('分母为 0 或缺值时不产生 NaN/Infinity', () {
      const zeroTotal = SystemMetric(
        cpuPercent: 10,
        cpuTemp: null,
        cpuFreqGHz: null,
        cpuCoreUsages: <double>[],
        ramUsedGB: 0,
        ramTotalGB: 0,
        gpuPercent: null,
        gpuTemp: null,
        vramUsedGB: null,
        vramTotalGB: null,
        diskUsedGB: 0,
        diskTotalGB: 0,
        netDownloadMBs: null,
        netUploadMBs: null,
        pingMs: null,
        healthScore: null,
      );
      expect(zeroTotal.ramPercent, isNull);
      expect(zeroTotal.diskPercent, isNull);
      expect(zeroTotal.diskFreeGB, isNull);
      expect(zeroTotal.ramPercent?.isNaN ?? false, isFalse);
    });

    test('fmtMetric 对 null 返回占位符而非 0', () {
      expect(fmtMetric(null), '--');
      expect(fmtMetric(null, digits: 2), '--');
      expect(fmtMetric(12.345, digits: 1), '12.3');
      expect(fmtMetricInt(null), '--');
      expect(fmtMetricIntOrNull(null), '--');
    });

    test('metricProgress 对 null 返回 0（不绘制），不抛异常', () {
      expect(metricProgress(null), 0.0);
      expect(metricProgress(null, scale: 15.0), 0.0);
      expect(metricProgress(50.0), 0.5);
      expect(metricProgress(500.0), 1.0, reason: '超量程应 clamp 到 1');
    });
  });
}
