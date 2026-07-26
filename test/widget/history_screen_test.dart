import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swit_xchange/viewmodels/history_viewmodel.dart';
import 'package:swit_xchange/screens/history_screen.dart';
import '../fakes/fake_conversion_repository.dart';
import '../fakes/test_data.dart';

void main() {
  Widget createHistoryScreen({bool seedRecords = false}) {
    final repo = FakeConversionRepository();
    if (seedRecords) {
      repo.saveSync(kSampleRecord);
      repo.saveSync(kSampleRecord2);
    }
    final vm = HistoryViewModel(conversionRepository: repo);

    return ChangeNotifierProvider<HistoryViewModel>.value(
      value: vm,
      child: const MaterialApp(home: HistoryScreen()),
    );
  }

  group('HistoryScreen', () {
    testWidgets('displays header with title', (tester) async {
      await tester.pumpWidget(createHistoryScreen());
      await tester.pumpAndSettle();

      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('displays empty state when no records', (tester) async {
      await tester.pumpWidget(createHistoryScreen());
      await tester.pumpAndSettle();

      expect(find.text('No conversions yet'), findsOneWidget);
      expect(
        find.text('Your saved conversions will appear here'),
        findsOneWidget,
      );
    });

    testWidgets('displays records when history exists', (tester) async {
      await tester.pumpWidget(createHistoryScreen(seedRecords: true));
      await tester.pumpAndSettle();

      expect(find.textContaining('USD'), findsWidgets);
      expect(find.textContaining('GBP'), findsWidgets);
    });

    testWidgets('clear all button shows confirmation dialog', (tester) async {
      await tester.pumpWidget(createHistoryScreen(seedRecords: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Clear History'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('hides clear button when no records', (tester) async {
      await tester.pumpWidget(createHistoryScreen());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    });
  });
}
