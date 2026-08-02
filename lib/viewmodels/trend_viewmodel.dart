import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/trend_state.dart';
import '../models/app_exceptions.dart';
import '../repositories/currency_repository.dart';

/// Drives the Trends screen: fetches a historical series and exposes it as
/// immutable state. Chart geometry (min/max/high/low) is computed in
/// TrendState rather than here, so it can never drift from the data.
class TrendViewModel extends ChangeNotifier {
  final CurrencyRepository _currencyRepository;

  TrendState _state = const TrendState();
  Timer? _debounceTimer;

  TrendState get state => _state;

  // Fetches on construction so the chart is populated before the user first
  // opens the tab, rather than showing an empty frame.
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

  // Shorter than the converter's 300ms: this debounces taps on period chips,
  // not typing, so the user is not mid-input and the wait is more noticeable.
  // It still collapses a rapid 7D -> 30D -> 90D sequence into one request.
  void _debouncedFetch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 200), () {
      fetchHistoricalRates();
    });
  }

  Future<void> fetchHistoricalRates() async {
    _state = _state.copyWith(status: TrendStatus.loading, clearError: true);
    notifyListeners();

    try {
      // Window is always relative to now, so the chart follows the calendar
      // without any stored date state to keep in sync.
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
      // Both branches produce the same message today. They are kept separate
      // because the typed case is the one worth distinguishing later, e.g.
      // "no data for this pair" versus a transport failure.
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
