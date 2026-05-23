import 'package:flutter_test/flutter_test.dart';
import 'package:quickly_bill/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const QuickBillApp());
    await tester.pumpAndSettle();

    // Verify app bar title
    expect(find.text('QuickBill'), findsOneWidget);
  });
}
