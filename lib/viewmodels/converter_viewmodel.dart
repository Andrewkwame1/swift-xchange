import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/converter_state.dart';
import '../models/conversion_record.dart';
import '../repositories/currency_repository.dart';
import '../repositories/conversion_repository.dart';

class ConverterViewModel extends ChangeNotifier {
  final CurrencyRepository _currencyRepository;
  final ConversionRepository _conversionRepository;

  ConverterState _state = const ConverterState();

  ConverterState get state => _state;

  ConverterViewModel({
    required this._currencyRepository,
    required this._conversionRepository,
  }) {
    convert();
  }

  void setFromCurrency(String code) {
    _state = _state.copyWith(fromCurrency: code);
    notifyListeners();
    convert();
  }

  void setToCurrency(String code) {
    _state = _state.copyWith(toCurrency: code);
    notifyListeners();
    convert();
  }

  void setAmount(double value) {
    _state = _state.copyWith(amount: value);
    notifyListeners();
    convert();
  }

  void swapCurrencies() {
    _state = _state.copyWith(
      fromCurrency: _state.toCurrency,
      toCurrency: _state.fromCurrency,
    );
    notifyListeners();
    convert();
  }

  Future<void> convert() async {
    if (_state.amount <= 0) {
      _state = _state.copyWith(result: 0, rate: 0);
      notifyListeners();
      return;
    }

    _state = _state.copyWith(
      status: ConversionStatus.loading,
      clearError: true,
    );
    notifyListeners();

    try {
      final conversionRate = await _currencyRepository.getConversionRate(
        from: _state.fromCurrency,
        to: _state.toCurrency,
      );
      _state = _state.copyWith(
        rate: conversionRate,
        result: _state.amount * conversionRate,
        status: ConversionStatus.success,
      );
    } catch (e) {
      final message = e.toString().contains('Currency pair not available')
          ? 'This currency pair is not supported.'
          : 'Failed to fetch rate. Check your connection.';
      _state = _state.copyWith(
        status: ConversionStatus.error,
        errorMessage: message,
      );
    }

    notifyListeners();
  }

  Future<void> saveConversion() async {
    if (!_state.canSave) return;

    final record = ConversionRecord(
      id: const Uuid().v4(),
      fromCurrency: _state.fromCurrency,
      toCurrency: _state.toCurrency,
      amount: _state.amount,
      result: _state.result,
      rate: _state.rate,
      timestamp: DateTime.now(),
    );

    await _conversionRepository.save(record);
  }
}