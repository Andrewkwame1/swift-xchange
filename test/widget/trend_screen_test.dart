import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swit_xchange/viewmodels/trend_viewmodel.dart';
import 'package:swit_xchange/screens/trend_screen.dart';
import '../fakes/fake_currency_repository.dart';

void main() {
  Widget createTrendScreen() {
    final vm = TrendViewModel(
      currencyRepository: FakeCurrencyRepository(),
    );

    return ChangeNotifierProvider<TrendViewModel>.value(
      value: vm,
      child: const MaterialApp(home: TrendScreen()),
    );
  }

  group('TrendScreen', () {
    testWidgets('displays currency pair header', (tester) async {
      await tester.pumpWidget(createTrendScreen());
      await tester.pumpAndSettle();

      expect(find.text('USD / EUR'), findsOneWidget);
    });

    testWidgets('displays time period selector chips', (tester) async {
      await tester.pumpWidget(createTrendScreen());
      await tester.pumpAndSettle();

      expect(find.text('7D'), findsOneWidget);
      expect(find.text('30D'), findsOneWidget);
      expect(find.text('90D'), findsOneWidget);
      expect(find.text('1Y'), findsOneWidget);
    });

    testWidgets('displays market sentiment section', (tester) async {
      await tester.pumpWidget(createTrendScreen());
      await tester.pumpAndSettle();

      expect(find.text('Market Sentiment'), findsOneWidget);
    });

    testWidgets('displays set rate alert button', (tester) async {
      await tester.pumpWidget(createTrendScreen());
      await tester.pumpAndSettle();

      expect(find.text('Set Rate Alert'), findsOneWidget);
    });

    testWidgets('displays default currencies in header', (tester) async {
      await tester.pumpWidget(createTrendScreen());
      await tester.pumpAndSettle();

      expect(find.text('USD / EUR'), findsOneWidget);
    });
  });
}