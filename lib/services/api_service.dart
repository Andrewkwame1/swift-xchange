import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _fawazBase =
      'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1';
  static const String _fawazFallback =
      'https://latest.currency-api.pages.dev/v1';
  static const String _frankfurterBase = 'https://api.frankfurter.dev/v2';

  final http.Client _httpClient;

  ApiService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  Future<Map<String, double>> getLatestRates({
    required String base,
    List<String>? symbols,
  }) async {
    final baseLower = base.toLowerCase();
    final uri = Uri.parse('$_fawazBase/currencies/$baseLower.json');

    Map<String, dynamic> data;
    try {
      data = await _fetchJson(uri);
    } catch (_) {
      final fallbackUri =
          Uri.parse('$_fawazFallback/currencies/$baseLower.json');
      data = await _fetchJson(fallbackUri);
    }

    final baseRates = data[baseLower] as Map<String, dynamic>?;
    if (baseRates == null) {
      throw Exception('No rates found for $base');
    }

    if (symbols != null && symbols.isNotEmpty) {
      final filtered = <String, double>{};
      for (final symbol in symbols) {
        final key = symbol.toLowerCase();
        if (baseRates.containsKey(key)) {
          filtered[symbol] = (baseRates[key] as num).toDouble();
        }
      }
      return filtered;
    }

    return baseRates.map(
      (key, value) => MapEntry(key.toUpperCase(), (value as num).toDouble()),
    );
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
    final startStr = _formatDate(startDate);
    final endStr = _formatDate(endDate);

    final uri = Uri.parse(
      '$_frankfurterBase/rates?base=$base&quotes=$target&from=$startStr&to=$endStr',
    );
    final response = await _httpClient.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final ratesMap = <String, double>{};

      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic> &&
              entry.containsKey('date') &&
              entry.containsKey('rate')) {
            ratesMap[entry['date'] as String] =
                (entry['rate'] as num).toDouble();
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

  Future<Map<String, dynamic>> _fetchJson(Uri uri) async {
    final response = await _httpClient.get(uri);
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to fetch rates: ${response.statusCode}');
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
