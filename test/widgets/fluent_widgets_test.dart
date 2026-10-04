// 基础组件 Widget 测试（T-15）
// 覆盖 GlassCard / StatusBadge / MiniSparklinePainter 的渲染契约与交互。
// 三者均为无状态展示型组件，不依赖平台通道；实际执行结果以 CI 为准。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/widgets/fluent_widgets.dart';

/// 以 Material 祖先包裹组件（GlassCard 依赖 Theme.of）。
Widget wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  group('GlassCard', () {
    testWidgets('渲染 child 内容', (WidgetTester tester) async {
      await tester.pumpWidget(wrap(const GlassCard(child: Text('卡片内容'))));
      expect(find.text('卡片内容'), findsOneWidget);
    });

    testWidgets('onTap 非空时创建 InkWell 并触发回调', (WidgetTester tester) async {
      int tapped = 0;
      await tester.pumpWidget(
        wrap(GlassCard(onTap: () => tapped++, child: const Text('可点击'))),
      );
      expect(find.byType(InkWell), findsOneWidget);
      await tester.tap(find.text('可点击'));
      await tester.pump();
      expect(tapped, 1);
    });

    testWidgets('onTap 为 null 时不创建 InkWell（纯展示容器）', (WidgetTester tester) async {
      await tester.pumpWidget(wrap(const GlassCard(child: Text('纯展示'))));
      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('自定义背景色与边框色生效', (WidgetTester tester) async {
      const Color custom = Color(0xFF102030);
      await tester.pumpWidget(
        wrap(
          const GlassCard(
            backgroundColor: custom,
            borderColor: custom,
            child: Text('配色'),
          ),
        ),
      );
      final Container container = tester.widget<Container>(
        find.descendant(of: find.byType(GlassCard), matching: find.byType(Container)),
      );
      final BoxDecoration decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, custom);
      expect(decoration.border!.top.color, custom);
    });
  });

  group('StatusBadge', () {
    testWidgets('渲染状态文案', (WidgetTester tester) async {
      await tester.pumpWidget(wrap(const StatusBadge(text: '运行中', color: Colors.green)));
      expect(find.text('运行中'), findsOneWidget);
    });

    testWidgets('icon 为 null 时不渲染图标，传值时渲染', (WidgetTester tester) async {
      await tester.pumpWidget(wrap(const StatusBadge(text: '无图标', color: Colors.blue)));
      expect(find.byIcon(Icons.check), findsNothing);

      await tester.pumpWidget(
        wrap(const StatusBadge(text: '有图标', color: Colors.blue, icon: Icons.check)),
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
    });
  });

  group('MiniSparklinePainter', () {
    test('shouldRepaint 恒为 true（趋势数据每帧变化，需重绘）', () {
      final MiniSparklinePainter painter = MiniSparklinePainter(
        data: const [10, 50, 90],
        color: Colors.blue,
      );
      expect(painter.shouldRepaint(painter), isTrue);
    });

    testWidgets('数据点少于 2 个时 paint 提前返回且渲染不抛异常',
        (WidgetTester tester) async {
      for (final List<double> data in <List<double>>[
        <double>[],
        <double>[42],
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 54.0,
                height: 14.0,
                child: CustomPaint(
                  painter: MiniSparklinePainter(data: data, color: Colors.blue),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: 'data=$data 不应导致绘制异常');
      }
    });
  });
}
