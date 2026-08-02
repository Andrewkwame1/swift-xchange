import '../models/currency.dart';

// Four states rather than a single `isLoading` bool. A bool cannot express
// the difference between "never asked" and "asked and got zero", which would
// make the result card show a misleading 0.00 on first paint.
enum ConversionStatus { idle, loading, success, error }

/// Immutable snapshot of the Converter screen. Every field is final; the only
/// way to express a change is [copyWith], which produces a replacement object.
/// That makes each transition explicit and prevents a half-updated state from
/// ever being rendered.
class ConverterState {
  final String fromCurrency;
  final String toCurrency;
  final double amount;
  final double result;
  final double rate;
  final ConversionStatus status;
  final String? errorMessage;

  const ConverterState({
    this.fromCurrency = 'USD',
    this.toCurrency = 'EUR',
    this.amount = 1.0,
    this.result = 0.0,
    this.rate = 0.0,
    this.status = ConversionStatus.idle,
    this.errorMessage,
  });

  Currency? get fromCurrencyObj => Currency.findByCode(fromCurrency);
  Currency? get toCurrencyObj => Currency.findByCode(toCurrency);

  // Computed from `status` rather than stored alongside it, so the two can
  // never disagree.
  bool get isLoading => status == ConversionStatus.loading;
  bool get hasError => status == ConversionStatus.error;

  // Gates the Convert button. Requires a real fetched rate and no in-flight
  // request, which stops a placeholder zero being written to history.
  bool get canSave => rate > 0 && !isLoading;

  ConverterState copyWith({
    String? fromCurrency,
    String? toCurrency,
    double? amount,
    double? result,
    double? rate,
    ConversionStatus? status,
    String? errorMessage,
    // Needed because `errorMessage: null` is indistinguishable from omitting
    // the argument under the `??` pattern below. Without this flag there
    // would be no way to clear an error once set.
    bool clearError = false,
  }) {
    return ConverterState(
      fromCurrency: fromCurrency ?? this.fromCurrency,
      toCurrency: toCurrency ?? this.toCurrency,
      amount: amount ?? this.amount,
      result: result ?? this.result,
      rate: rate ?? this.rate,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
