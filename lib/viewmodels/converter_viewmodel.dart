import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/converter_state.dart';
import '../models/conversion_record.dart';
import '../models/app_exceptions.dart';
import '../repositories/currency_repository.dart';
import '../repositories/conversion_repository.dart';

class ConverterViewModel extends ChangeNotifier {
  final CurrencyRepository _currencyRepository;
  final ConversionRepository _conversionRepository;

  ConverterState _state = const ConverterState();
  Timer? _debounceTimer;

  ConverterState get state => _state;

  ConverterViewModel({
    required this._currencyRepository,
    required this._conversionRepository,
  }) {
    convert();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void setFromCurrency(String code) {
    if (code.length != 3) return;
    _state = _state.copyWith(fromCurrency: code);
    notifyListeners();
    _debouncedConvert();
  }

  void setToCurrency(String code) {
    if (code.length != 3) return;
    _state = _state.copyWith(toCurrency: code);
    notifyListeners();
    _debouncedConvert();
  }

  void setAmount(double value) {
    if (value > 1e15) return;
    _state = _state.copyWith(amount: value);
    notifyListeners();
    _debouncedConvert();
  }

  void swapCurrencies() {
    _state = _state.copyWith(
      fromCurrency: _state.toCurrency,
      toCurrency: _state.fromCurrency,
    );
    notifyListeners();
    _debouncedConvert();
  }

  void _debouncedConvert() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      convert();
    });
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
    } on CurrencyNotSupportedException {
      _state = _state.copyWith(
        status: ConversionStatus.error,
        errorMessage: 'This currency pair is not supported.',
      );
    } catch (_) {
      _state = _state.copyWith(
        status: ConversionStatus.error,
        errorMessage: 'Failed to fetch rate. Check your connection.',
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
