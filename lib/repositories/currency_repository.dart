import '../services/api_service.dart';

class CurrencyRepository {
  final ApiService _apiService;

  CurrencyRepository({required this._apiService});

  Future<double> getConversionRate({
    required String from,
    required String to,
  }) {
    return _apiService.getConversionRate(from: from, to: to);
  }

  Future<Map<String, double>> getHistoricalRates({
    required String base,
    required String target,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _apiService.getHistoricalRates(
      base: base,
      target: target,
      startDate: startDate,
      endDate: endDate,
    );
  }
}