import '../models/currency.dart';

enum ConversionStatus { idle, loading, success, error }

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

  bool get isLoading => status == ConversionStatus.loading;
  bool get hasError => status == ConversionStatus.error;
  bool get canSave => rate > 0 && !isLoading;

  ConverterState copyWith({
    String? fromCurrency,
    String? toCurrency,
    double? amount,
    double? result,
    double? rate,
    ConversionStatus? status,
    String? errorMessage,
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
