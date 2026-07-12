import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swit_xchange/viewmodels/converter_viewmodel.dart';
import 'package:swit_xchange/viewmodels/history_viewmodel.dart';
import 'package:swit_xchange/viewmodels/trend_viewmodel.dart';
import 'package:swit_xchange/screens/home_screen.dart';
import 'fakes/fake_currency_repository.dart';
import 'fakes/fake_conversion_repository.dart';

void main() {
  Widget buildApp() {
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

  testWidgets('App renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('SwiftXchange'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}