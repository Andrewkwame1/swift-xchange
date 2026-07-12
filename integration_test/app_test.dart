import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swit_xchange/viewmodels/converter_viewmodel.dart';
import 'package:swit_xchange/viewmodels/history_viewmodel.dart';
import 'package:swit_xchange/viewmodels/trend_viewmodel.dart';
import 'package:swit_xchange/screens/home_screen.dart';
import '../test/fakes/fake_currency_repository.dart';
import '../test/fakes/fake_conversion_repository.dart';

void main() {
  late FakeCurrencyRepository currencyRepo;
  late FakeConversionRepository conversionRepo;

  setUp(() {
    currencyRepo = FakeCurrencyRepository();
    conversionRepo = FakeConversionRepository();
  });

  Widget buildApp({int initialIndex = 0}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ConverterViewModel(
            currencyRepository: currencyRepo,
            conversionRepository: conversionRepo,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HistoryViewModel(conversionRepository: conversionRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => TrendViewModel(currencyRepository: currencyRepo),
        ),
      ],
      child: MaterialApp(home: HomeScreen()),
    );
  }

  group('App Integration Flow', () {
    testWidgets('full conversion flow: enter amount and see result',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Initial conversion result is shown (1 * 0.92 = 0.92)
      expect(find.text('0.9200'), findsOneWidget);

      // Enter new amount
      final amountField = find.byType(TextField);
      await tester.tap(amountField);
      await tester.pumpAndSettle();
      await tester.enterText(amountField, '100');
      await tester.pumpAndSettle();

      // Result should update (100 * 0.92 = 92)
      expect(find.text('92.0000'), findsOneWidget);
    });

    testWidgets('swap currencies updates the display', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Tap swap button
      await tester.tap(find.byIcon(Icons.swap_vert_rounded));
      await tester.pumpAndSettle();

      // From and To should swap: now from EUR, to USD
      expect(find.text('0.9200'), findsOneWidget);
    });

    testWidgets('save conversion works and shows snackbar', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Tap save button
      await tester.tap(find.text('Save Conversion'));
      await tester.pumpAndSettle();

      // Should show snackbar
      expect(find.text('Conversion saved to history'), findsOneWidget);
    });

    testWidgets('error state shows error text', (tester) async {
      currencyRepo.shouldFail = true;

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Should show error text (exception message)
      expect(find.textContaining('Exception'), findsOneWidget);
    });
  });
}
