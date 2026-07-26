import 'package:flutter_test/flutter_test.dart';
import 'package:swit_xchange/viewmodels/trend_viewmodel.dart';
import 'package:swit_xchange/models/trend_state.dart';
import '../fakes/fake_currency_repository.dart';

void main() {
  group('TrendViewModel', () {
    late FakeCurrencyRepository currencyRepo;
    late TrendViewModel viewModel;

    setUp(() {
      currencyRepo = FakeCurrencyRepository();
    });

    tearDown(() {
      viewModel.dispose();
    });

    TrendViewModel createViewModel() {
      return TrendViewModel(currencyRepository: currencyRepo);
    }

    test('initial state has default USD to EUR with 7 days', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      expect(viewModel.state.fromCurrency, 'USD');
      expect(viewModel.state.toCurrency, 'EUR');
      expect(viewModel.state.selectedDays, 7);
    });

    test('fetches historical rates on creation', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      expect(viewModel.state.status, TrendStatus.success);
      expect(viewModel.state.hasData, true);
    });

    test('setSelectedDays updates days and refetches', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.setSelectedDays(30);
      await Future<void>.delayed(Duration(milliseconds: 400));

      expect(viewModel.state.selectedDays, 30);
      expect(viewModel.state.historicalRates.length, 31);
    });

    test('setFromCurrency updates and refetches', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.setFromCurrency('GBP');
      await Future<void>.delayed(Duration(milliseconds: 50));

      expect(viewModel.state.fromCurrency, 'GBP');
      expect(viewModel.state.status, TrendStatus.success);
    });

    test('setToCurrency updates and refetches', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.setToCurrency('JPY');
      await Future<void>.delayed(Duration(milliseconds: 50));

      expect(viewModel.state.toCurrency, 'JPY');
    });

    test('error state on network failure', () async {
      currencyRepo.shouldFail = true;
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      expect(viewModel.state.status, TrendStatus.error);
      expect(viewModel.state.hasError, true);
      expect(viewModel.state.errorMessage, isNotNull);
    });

    test('computed high/low/current values are correct', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      final state = viewModel.state;
      expect(state.highValue, greaterThanOrEqualTo(state.lowValue));
      expect(state.currentValue, state.sortedValues.last);
    });
  });
}
