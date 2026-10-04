import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/main.dart';

void main() {
  testWidgets('SysMaster smoke test', (WidgetTester tester) async {
    // 桌面应用实际窗口远大于 flutter test 默认的 800x600；此处按 1600x1000 渲染，
    // 只验证「应用可启动并渲染品牌标识」，不把极窄视口下的布局问题混入冒烟测试。
    // 仪表盘在窄视口下的卡片溢出问题已单列为 T-18。
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SysMasterApp());
    expect(find.text('SysMaster'), findsOneWidget);
  });
}
