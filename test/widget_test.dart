import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/main.dart';

void main() {
  testWidgets('SysMaster smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SysMasterApp());
    expect(find.text('SysMaster'), findsOneWidget);
  });
}
