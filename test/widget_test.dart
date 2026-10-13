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

    // MainShell.initState 会立即发起 3 次 PowerShell 采集（各带 8s timeout
    // 定时器），并启动 3 个周期定时器与空闲触发器。若不断言后直接结束测试体，
    // binding 会报「A Timer is still pending even after the widget tree was
    // disposed」而失败。故先卸载触发 dispose 取消周期定时器，再在真实时间中
    // 等待采集完成，让其 timeout 定时器随 Future 结束一并取消。
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future.delayed(const Duration(seconds: 3)),
    );
  });
}
