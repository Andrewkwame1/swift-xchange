import '../models/currency.dart';

enum TrendStatus { idle, loading, success, error }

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

  List<String> get sortedDates => historicalRates.keys.toList()..sort();

  List<double> get sortedValues =>
      sortedDates.map((d) => historicalRates[d]!).toList();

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

  double get currentValue => sortedValues.isNotEmpty ? sortedValues.last : 0;
  double get highValue =>
      sortedValues.isNotEmpty
          ? sortedValues.reduce((a, b) => a > b ? a : b)
          : 0;
  double get lowValue =>
      sortedValues.isNotEmpty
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
