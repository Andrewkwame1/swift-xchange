import '../services/api_service.dart';

class CurrencyRepository {
  final ApiService _apiService;

  CurrencyRepository({required ApiService apiService})
      : _apiService = apiService; // ignore: prefer_initializing_formals

  Future<double> getConversionRate({
    required String from,
    required String to,
  }) {
    return _apiService.getConversionRate(from: from, to: to);
  }

  Future<Map<String, double>> getLatestRates({
    required String base,
    List<String>? symbols,
  }) {
    return _apiService.getLatestRates(base: base, symbols: symbols);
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
