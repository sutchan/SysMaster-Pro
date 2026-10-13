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

    // 整个应用生命周期必须放在 runAsync 的真实异步区中：MainShell.initState 会
    // 立即发起 3 次 PowerShell 采集（Process.run），在 fake_async 下会留下永不
    // 触发的 FakeTimer，teardown 断言「无 pending Timer」必然失败。runAsync 让
    // 进程在真实区执行（或 8s 超时结束），其定时器随 Future 一并取消。
    await tester.runAsync(() async {
      await tester.pumpWidget(const SysMasterApp());
      expect(find.text('SysMaster'), findsOneWidget);

      // 卸载触发 dispose：AppController.dispose 取消周期定时器与空闲触发器。
      await tester.pumpWidget(const SizedBox());

      // 3 次采集是已 unawaited 的 Future，其 8s 超时定时器只能等真实时间流逝至
      // 超时后随 Future 结束取消。等待 9s（>8s 上限）确保无 pending Timer。
      await Future.delayed(const Duration(seconds: 9));
    });
  });
}
