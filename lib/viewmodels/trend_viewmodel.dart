import 'package:flutter/foundation.dart';
import '../models/trend_state.dart';
import '../repositories/currency_repository.dart';

class TrendViewModel extends ChangeNotifier {
  final CurrencyRepository _currencyRepository;

  TrendState _state = const TrendState();

  TrendState get state => _state;

  TrendViewModel({required this._currencyRepository}) {
    fetchHistoricalRates();
  }

  void setFromCurrency(String code) {
    _state = _state.copyWith(fromCurrency: code);
    notifyListeners();
    fetchHistoricalRates();
  }

  void setToCurrency(String code) {
    _state = _state.copyWith(toCurrency: code);
    notifyListeners();
    fetchHistoricalRates();
  }

  void setSelectedDays(int days) {
    _state = _state.copyWith(selectedDays: days);
    notifyListeners();
    fetchHistoricalRates();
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
    } catch (e) {
      _state = _state.copyWith(
        status: TrendStatus.error,
        errorMessage: 'Failed to load historical data',
      );
    }

    notifyListeners();
  }
}