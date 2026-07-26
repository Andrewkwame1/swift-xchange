import 'package:flutter_test/flutter_test.dart';
import 'package:swit_xchange/viewmodels/converter_viewmodel.dart';
import 'package:swit_xchange/models/converter_state.dart';
import '../fakes/fake_currency_repository.dart';
import '../fakes/fake_conversion_repository.dart';

void main() {
  group('ConverterViewModel', () {
    late FakeCurrencyRepository currencyRepo;
    late FakeConversionRepository conversionRepo;
    late ConverterViewModel viewModel;

    setUp(() {
      currencyRepo = FakeCurrencyRepository();
      conversionRepo = FakeConversionRepository();
    });

    tearDown(() {
      viewModel.dispose();
    });

    ConverterViewModel createViewModel() {
      return ConverterViewModel(
        currencyRepository: currencyRepo,
        conversionRepository: conversionRepo,
      );
    }

    test('initial state has default USD to EUR', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.fromCurrency, 'USD');
      expect(viewModel.state.toCurrency, 'EUR');
      expect(viewModel.state.amount, 1.0);
    });

    test('converts successfully on creation', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      expect(viewModel.state.status, ConversionStatus.success);
      expect(viewModel.state.rate, 0.92);
      expect(viewModel.state.result, 0.92);
    });

    test('setFromCurrency updates state and triggers conversion', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.setFromCurrency('GBP');
      await Future<void>.delayed(Duration(milliseconds: 400));

      expect(viewModel.state.fromCurrency, 'GBP');
      expect(viewModel.state.status, ConversionStatus.success);
    });

    test('setToCurrency updates state and triggers conversion', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.setToCurrency('JPY');
      await Future<void>.delayed(Duration(milliseconds: 400));

      expect(viewModel.state.toCurrency, 'JPY');
      expect(viewModel.state.result, 149.5);
    });

    test('setAmount updates amount and recalculates result', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.setAmount(10);
      await Future<void>.delayed(Duration(milliseconds: 400));

      expect(viewModel.state.amount, 10.0);
      expect(viewModel.state.result, closeTo(9.2, 0.001)); // 10 * 0.92
    });

    test('swapCurrencies exchanges from and to', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.swapCurrencies();
      await Future<void>.delayed(Duration(milliseconds: 400));

      expect(viewModel.state.fromCurrency, 'EUR');
      expect(viewModel.state.toCurrency, 'USD');
    });

    test('setAmount to zero results in zero rate and result', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.setAmount(0);
      await Future<void>.delayed(Duration(milliseconds: 400));

      expect(viewModel.state.rate, 0);
      expect(viewModel.state.result, 0);
    });

    test('error state on network failure', () async {
      currencyRepo.shouldFail = true;
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      expect(viewModel.state.status, ConversionStatus.error);
      expect(viewModel.state.hasError, true);
      expect(viewModel.state.errorMessage, isNotNull);
    });

    test('saveConversion adds record to repository', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      await viewModel.saveConversion();
      expect(conversionRepo.getAll().length, 1);
    });

    test('saveConversion does nothing when rate is zero', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration(milliseconds: 50));

      viewModel.setAmount(0);
      await Future<void>.delayed(Duration(milliseconds: 400));

      await viewModel.saveConversion();
      expect(conversionRepo.getAll(), isEmpty);
    });
  });
}
