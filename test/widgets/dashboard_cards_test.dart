// 仪表盘卡片 Widget 测试（T-15）
// 覆盖 MetricCard 与 HealthScoreDial 的渲染契约、边界取值与交互回调。
// 两者为无状态展示型组件，不依赖平台通道；实际执行结果以 CI 为准。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

Widget buildDial(int score, {VoidCallback? onScan}) {
  return HealthScoreDial(
    score: score,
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
  });
}
