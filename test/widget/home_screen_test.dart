import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swit_xchange/viewmodels/converter_viewmodel.dart';
import 'package:swit_xchange/viewmodels/history_viewmodel.dart';
import 'package:swit_xchange/viewmodels/trend_viewmodel.dart';
import 'package:swit_xchange/screens/home_screen.dart';
import '../fakes/fake_currency_repository.dart';
import '../fakes/fake_conversion_repository.dart';

void main() {
  Widget buildApp({int initialIndex = 0}) {
    final currencyRepo = FakeCurrencyRepository();
    final conversionRepo = FakeConversionRepository();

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

  group('HomeScreen', () {
    testWidgets('displays title', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('SwiftXchange'), findsOneWidget);
    });

    testWidgets('displays amount input', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('displays swap button', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.swap_vert), findsOneWidget);
    });

    testWidgets('displays convert button', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Convert'), findsOneWidget);
    });

    testWidgets('displays Amount to exchange label', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Amount to exchange'), findsOneWidget);
    });

    testWidgets('displays From and To cards with currencies', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('From'), findsOneWidget);
      expect(find.text('To'), findsOneWidget);
      expect(find.textContaining('USD'), findsWidgets);
      expect(find.textContaining('EUR'), findsWidgets);
    });

    testWidgets('displays Market Rates section', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Market Rates'), findsOneWidget);
      expect(find.text('Our Buy Price'), findsOneWidget);
      expect(find.text('Our Sell Price'), findsOneWidget);
      expect(find.text('Interbank Mid'), findsOneWidget);
    });
  });
}
