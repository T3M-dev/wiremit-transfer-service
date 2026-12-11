import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_mobile/main.dart';

void main() {
  test('amount parser enforces the API range and cent precision', () {
    expect(parseAmountCents('10'), 1000);
    expect(parseAmountCents('66.67'), 6667);
    expect(parseAmountCents('1000.00'), 100000);
    expect(parseAmountCents('9.99'), isNull);
    expect(parseAmountCents('1000.01'), isNull);
    expect(parseAmountCents('10.001'), isNull);
    expect(parseAmountCents('abc'), isNull);
  });

  testWidgets('send screen explains the demo and validates amount', (
    tester,
  ) async {
    await tester.pumpWidget(const WiremitApp());
    expect(find.text('Send money'), findsOneWidget);
    expect(find.textContaining('Demo mode'), findsOneWidget);
    await tester.ensureVisible(find.text('Create transfer'));
    await tester.tap(find.text('Create transfer'));
    await tester.pump();
    expect(find.textContaining('up to two decimal places'), findsOneWidget);
  });
}
