import '../services/api_service.dart';

/// Single source of truth for exchange-rate data.
///
/// These methods are currently pure pass-throughs to ApiService, which
/// invites the question: why does this layer exist at all?
///
/// Two concrete payoffs, both already realised in this project:
///
///  1. The rate provider changed — from a single Frankfurter v1 endpoint to a
///     CDN primary with a mirror fallback — and not one ViewModel or screen
///     was touched. The change stopped at the service beneath this class.
///
///  2. Tests inject FakeCurrencyRepository in place of this class. The
///     ViewModels cannot tell the difference, which is what allows 38 unit
///     tests to run with no network and no device.
///
/// Caching and retry policy would also belong here rather than in the
/// ViewModels, if either is added later.
class CurrencyRepository {
  final ApiService _apiService;

  CurrencyRepository({required this._apiService});

  Future<double> getConversionRate({required String from, required String to}) {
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
