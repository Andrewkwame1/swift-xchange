import 'package:swit_xchange/repositories/currency_repository.dart';

class FakeCurrencyRepository implements CurrencyRepository {
  final Map<String, double> _rates;
  bool shouldFail;

  FakeCurrencyRepository({
    Map<String, double>? rates,
    this.shouldFail = false,
  }) : _rates = rates ??
            const {
              'EUR': 0.92,
              'GBP': 0.79,
              'JPY': 149.5,
              'CAD': 1.36,
              'AUD': 1.53,
            };

  @override
  Future<double> getConversionRate({
    required String from,
    required String to,
  }) async {
    if (shouldFail) {
      throw Exception('Network error');
    }
    if (_rates.containsKey(to)) {
      return _rates[to]!;
    }
    throw Exception('Currency pair not available: $from -> $to');
  }

  @override
  Future<Map<String, double>> getLatestRates({
    required String base,
    List<String>? symbols,
  }) async {
    if (shouldFail) throw Exception('Network error');
    return _rates;
  }

  @override
  Future<Map<String, double>> getHistoricalRates({
    required String base,
    required String target,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (shouldFail) throw Exception('Network error');

    final rates = <String, double>{};
    final days = endDate.difference(startDate).inDays;
    for (var i = 0; i <= days; i++) {
      final date = startDate.add(Duration(days: i));
      final dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      rates[dateStr] = 0.92 + (i * 0.001);
    }
    return rates;
  }
}
