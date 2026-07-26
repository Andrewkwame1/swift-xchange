import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/trend_state.dart';
import '../models/app_exceptions.dart';
import '../repositories/currency_repository.dart';

class TrendViewModel extends ChangeNotifier {
  final CurrencyRepository _currencyRepository;

  TrendState _state = const TrendState();
  Timer? _debounceTimer;

  TrendState get state => _state;

  TrendViewModel({required this._currencyRepository}) {
    fetchHistoricalRates();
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
    _debouncedFetch();
  }

  void setToCurrency(String code) {
    if (code.length != 3) return;
    _state = _state.copyWith(toCurrency: code);
    notifyListeners();
    _debouncedFetch();
  }

  void setSelectedDays(int days) {
    _state = _state.copyWith(selectedDays: days);
    notifyListeners();
    _debouncedFetch();
  }

  void _debouncedFetch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 200), () {
      fetchHistoricalRates();
    });
  }

  Future<void> fetchHistoricalRates() async {
    _state = _state.copyWith(
      status: TrendStatus.loading,
      clearError: true,
    );
    notifyListeners();

    try {
      final now = DateTime.now();
      final start = now.subtract(Duration(days: _state.selectedDays));
      final rates = await _currencyRepository.getHistoricalRates(
        base: _state.fromCurrency,
        target: _state.toCurrency,
        startDate: start,
        endDate: now,
      );
      _state = _state.copyWith(
        historicalRates: rates,
        status: TrendStatus.success,
      );
    } on HistoricalRateFetchException {
      _state = _state.copyWith(
        status: TrendStatus.error,
        errorMessage: 'Failed to load historical data',
      );
    } catch (_) {
      _state = _state.copyWith(
        status: TrendStatus.error,
        errorMessage: 'Failed to load historical data',
      );
    }

    notifyListeners();
  }
}