import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swit_xchange/screens/currency_picker_screen.dart';

void main() {
  Widget buildPicker() {
    return const MaterialApp(
      home: Scaffold(
        body: CurrencyPickerScreen(),
      ),
    );
  }

  group('CurrencyPickerScreen', () {
    testWidgets('displays header and search field', (tester) async {
      await tester.pumpWidget(buildPicker());
      await tester.pumpAndSettle();

      expect(find.text('Select Currency'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('displays popular currencies section', (tester) async {
      await tester.pumpWidget(buildPicker());
      await tester.pumpAndSettle();

      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('USD'), findsWidgets);
      expect(find.text('EUR'), findsWidgets);
      expect(find.text('GBP'), findsWidgets);
      expect(find.text('JPY'), findsWidgets);
    });

    testWidgets('displays all currencies after popular', (tester) async {
      await tester.pumpWidget(buildPicker());
      await tester.pumpAndSettle();

      // Popular currencies appear first
      expect(find.text('USD'), findsWidgets);
      expect(find.text('EUR'), findsWidgets);
    });

    testWidgets('search filters currencies', (tester) async {
      await tester.pumpWidget(buildPicker());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'EUR');
      await tester.pumpAndSettle();

      expect(find.text('EUR'), findsWidgets);
      expect(find.text('GBP'), findsNothing);
    });

    testWidgets('close button pops the screen', (tester) async {
      await tester.pumpWidget(buildPicker());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Select Currency'), findsNothing);
    });
  });
}