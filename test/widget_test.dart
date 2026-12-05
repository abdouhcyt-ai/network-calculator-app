// اختبار بسيط لحاسبة الشبكة: الافتراضي 192.168.1.0/24
// يجب أن يعطي عنوان شبكة 192.168.1.0، وبث 192.168.1.255،
// و 254 جهازاً صالحاً، من 192.168.1.1 إلى 192.168.1.254.

import 'package:flutter_test/flutter_test.dart';

import 'package:test_app/main.dart';

void main() {
  testWidgets('Network calculator smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NetworkCalculatorApp());

    // عنوان التطبيق ظاهر.
    expect(find.text('حاسبة الشبكة'), findsWidgets);

    // اضغط زر الحساب بالقيم الافتراضية.
    await tester.tap(find.text('احسب'));
    await tester.pump();

    // نتائج 192.168.1.0/24.
    expect(find.text('192.168.1.0'), findsWidgets);
    expect(find.text('192.168.1.255'), findsOneWidget);
    expect(find.text('254'), findsOneWidget);
    expect(find.text('192.168.1.1'), findsOneWidget);
    expect(find.text('192.168.1.254'), findsOneWidget);
  });
}
