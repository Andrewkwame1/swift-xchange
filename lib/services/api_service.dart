import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://api.frankfurter.dev/v1';

  final http.Client _httpClient;

  ApiService({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  Future<Map<String, double>> getLatestRates({
    required String base,
    List<String>? symbols,
  }) async {
    final queryParams = <String, String>{'base': base};
    if (symbols != null && symbols.isNotEmpty) {
      queryParams['symbols'] = symbols.join(',');
    }

    final uri = Uri.parse(
      '$_baseUrl/latest',
    ).replace(queryParameters: queryParams);
    final response = await _httpClient.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final rates = (data['rates'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      );
      return rates;
    } else {
      throw Exception('Failed to fetch latest rates: ${response.statusCode}');
    }
  }

  Future<double> getConversionRate({
    required String from,
    required String to,
  }) async {
    final rates = await getLatestRates(base: from, symbols: [to]);
    if (rates.containsKey(to)) {
      return rates[to]!;
    }
    throw Exception('Currency pair not available: $from -> $to');
  }

  Future<Map<String, double>> getHistoricalRates({
    required String base,
    required String target,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final startStr =
        '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';
    final endStr =
        '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}';

    final uri = Uri.parse(
      '$_baseUrl/$startStr..$endStr?base=$base&symbols=$target',
    );
    final response = await _httpClient.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final ratesMap = <String, double>{};

      if (data['rates'] != null) {
        final rates = data['rates'] as Map<String, dynamic>;
        for (final entry in rates.entries) {
          final dayRates = entry.value as Map<String, dynamic>;
          if (dayRates.containsKey(target)) {
            ratesMap[entry.key] = (dayRates[target] as num).toDouble();
          }
        }
      }

      return ratesMap;
    } else {
      throw Exception(
        'Failed to fetch historical rates: ${response.statusCode}',
      );
    }
  }
}
