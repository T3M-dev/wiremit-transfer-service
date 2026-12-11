import 'package:flutter/material.dart';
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

  test('amount errors identify the correction needed', () {
    expect(amountValidationMessage(''), 'Enter an amount.');
    expect(amountValidationMessage('9.99'), 'Minimum transfer is USD 10.00.');
    expect(
      amountValidationMessage('10.001'),
      'Use digits and up to two decimal places.',
    );
    expect(
      amountValidationMessage('1000.01'),
      'Maximum transfer is USD 1,000.00.',
    );
    expect(amountValidationMessage('100.00'), isNull);
  });

  testWidgets('send screen explains the demo and validates amount', (
    tester,
  ) async {
    await tester.pumpWidget(const WiremitApp());
    expect(find.text('Create a transfer'), findsOneWidget);
    expect(find.textContaining('Demo mode'), findsOneWidget);
    await tester.ensureVisible(find.text('Create pending transfer'));
    await tester.tap(find.text('Create pending transfer'));
    await tester.pump();
    expect(find.text('Enter an amount.'), findsOneWidget);
  });

  testWidgets('wide screens frame the app against a separate background', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WiremitApp());
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == const Color(0xFFE9F1EF),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
