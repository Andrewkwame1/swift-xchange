import '../models/currency.dart';

enum TrendStatus { idle, loading, success, error }

/// Immutable state for the Trends screen, plus all the chart geometry.
///
/// The min/max/high/low values are computed here rather than in the widget so
/// the axis bounds are always derived from the exact data being plotted, and
/// so they can be unit-tested without rendering a chart.
class TrendState {
  final String fromCurrency;
  final String toCurrency;
  final int selectedDays;
  final Map<String, double> historicalRates;
  final TrendStatus status;
  final String? errorMessage;

  const TrendState({
    this.fromCurrency = 'USD',
    this.toCurrency = 'EUR',
    this.selectedDays = 7,
    this.historicalRates = const {},
    this.status = TrendStatus.idle,
    this.errorMessage,
  });

  Currency? get fromCurrencyObj => Currency.findByCode(fromCurrency);
  Currency? get toCurrencyObj => Currency.findByCode(toCurrency);

  bool get isLoading => status == TrendStatus.loading;
  bool get hasError => status == TrendStatus.error;
  bool get hasData => historicalRates.isNotEmpty;

  // The API returns an unordered map. Dates are ISO 8601, so a plain string
  // sort is chronologically correct and avoids parsing every key.
  List<String> get sortedDates => historicalRates.keys.toList()..sort();

  List<double> get sortedValues =>
      sortedDates.map((d) => historicalRates[d]!).toList();

  // 15% headroom above and below the data, so the line never touches the edge
  // of the chart frame. Exchange rates move within a narrow band, and without
  // padding a normal week would render as a flat line pinned to the border.
  //
  // EDGE CASE: if every value in the window is identical the range is zero,
  // padding collapses, and minY == maxY. fl_chart draws a degenerate axis.
  // Rare in practice (it needs a completely static rate) but unhandled.
  double get minY {
    if (sortedValues.isEmpty) return 0;
    final min = sortedValues.reduce((a, b) => a < b ? a : b);
    final range = maxY - min;
    return min - range * 0.15;
  }

  double get maxY {
    if (sortedValues.isEmpty) return 0;
    final max = sortedValues.reduce((a, b) => a > b ? a : b);
    final range = max - sortedValues.reduce((a, b) => a < b ? a : b);
    return max + range * 0.15;
  }

  // All three guard against an empty series, which is the state during the
  // first load and after a failed fetch — reduce() on an empty list throws.
  double get currentValue => sortedValues.isNotEmpty ? sortedValues.last : 0;
  double get highValue => sortedValues.isNotEmpty
      ? sortedValues.reduce((a, b) => a > b ? a : b)
      : 0;
  double get lowValue => sortedValues.isNotEmpty
      ? sortedValues.reduce((a, b) => a < b ? a : b)
      : 0;

  TrendState copyWith({
    String? fromCurrency,
    String? toCurrency,
    int? selectedDays,
    Map<String, double>? historicalRates,
    TrendStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrendState(
      fromCurrency: fromCurrency ?? this.fromCurrency,
      toCurrency: toCurrency ?? this.toCurrency,
      selectedDays: selectedDays ?? this.selectedDays,
      historicalRates: historicalRates ?? this.historicalRates,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
