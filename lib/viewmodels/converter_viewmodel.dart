import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/converter_state.dart';
import '../models/conversion_record.dart';
import '../models/app_exceptions.dart';
import '../repositories/currency_repository.dart';
import '../repositories/conversion_repository.dart';

/// Owns all conversion logic and state. The Converter screen holds none of
/// it — it reads [state] and forwards user intent to the methods below.
class ConverterViewModel extends ChangeNotifier {
  final CurrencyRepository _currencyRepository;
  final ConversionRepository _conversionRepository;

  // State is private with a read-only getter. Nothing outside this class can
  // write it, which is what makes every transition traceable to a method here.
  ConverterState _state = const ConverterState();
  Timer? _debounceTimer;

  ConverterState get state => _state;

  // Converts immediately on construction so the screen has a real rate to
  // show on first paint rather than an empty result card.
  ConverterViewModel({
    required this._currencyRepository,
    required this._conversionRepository,
  }) {
    convert();
  }

  // Cancelling matters: a pending timer firing after disposal would call
  // notifyListeners() on a dead notifier and throw.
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

  // Upper bound guards against a pasted or fuzzed value large enough to lose
  // double precision and produce a meaningless result.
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

  // Typing "100" fires three onChanged events. Without this, that is three
  // network round-trips for one intention. Each keystroke cancels the pending
  // timer, so only the final pause actually reaches the network.
  // 300ms is tuned for typing; TrendViewModel uses 200ms because its input is
  // taps on period chips rather than characters.
  void _debouncedConvert() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      convert();
    });
  }

  Future<void> convert() async {
    // Zero or negative: clear the figures and return without a request. There
    // is nothing to ask the API and no error to report.
    if (_state.amount <= 0) {
      _state = _state.copyWith(result: 0, rate: 0);
      notifyListeners();
      return;
    }

    // clearError wipes any previous failure, otherwise a stale message would
    // sit under the new spinner.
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
      // Caught specifically so the user gets an actionable message: an
      // unsupported pair is a different problem from a dropped connection,
      // and retrying will not fix it.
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

  // Called by the Convert button. Note the button saves rather than
  // calculates — the result is already live on screen by this point.
  Future<void> saveConversion() async {
    // canSave is false while loading or when no rate has been fetched, which
    // stops a placeholder zero from being written to history.
    if (!_state.canSave) return;

    final record = ConversionRecord(
      // UUID rather than a list index, so deletion cannot shift the identity
      // of the records around it.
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
