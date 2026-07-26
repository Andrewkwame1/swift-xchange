import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/app_exceptions.dart';
import 'pinned_http_client.dart';

class ApiService {
  static const String _fawazBase =
      'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1';
  static const String _fawazFallback =
      'https://latest.currency-api.pages.dev/v1';
  static const String _frankfurterBase = 'https://api.frankfurter.dev/v2';

  static final _currencyCodePattern = RegExp(r'^[A-Z]{3}$');

  final http.Client _httpClient;

  ApiService({http.Client? httpClient})
    : _httpClient = httpClient ?? PinnedHttpClient.production();

  static bool isValidCurrencyCode(String code) =>
      _currencyCodePattern.hasMatch(code);

  Future<Map<String, double>> getLatestRates({
    required String base,
    List<String>? symbols,
  }) async {
    if (!isValidCurrencyCode(base)) {
      throw const RateFetchException();
    }

    final baseLower = base.toLowerCase();
    final uri = Uri.parse('$_fawazBase/currencies/$baseLower.json');

    Map<String, dynamic> data;
    try {
      data = await _fetchJson(uri);
    } catch (_) {
      final fallbackUri = Uri.parse(
        '$_fawazFallback/currencies/$baseLower.json',
      );
      data = await _fetchJson(fallbackUri);
    }

    final baseRates = data[baseLower] as Map<String, dynamic>?;
    if (baseRates == null) {
      throw const RateFetchException();
    }

    if (symbols != null && symbols.isNotEmpty) {
      final filtered = <String, double>{};
      for (final symbol in symbols) {
        if (!isValidCurrencyCode(symbol)) continue;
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
    if (!isValidCurrencyCode(from) || !isValidCurrencyCode(to)) {
      throw CurrencyNotSupportedException(from, to);
    }

    final rates = await getLatestRates(base: from, symbols: [to]);
    if (rates.containsKey(to)) {
      return rates[to]!;
    }
    throw CurrencyNotSupportedException(from, to);
  }

  Future<Map<String, double>> getHistoricalRates({
    required String base,
    required String target,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (!isValidCurrencyCode(base) || !isValidCurrencyCode(target)) {
      throw const HistoricalRateFetchException();
    }

    final startStr = _formatDate(startDate);
    final endStr = _formatDate(endDate);

    final uri = Uri.parse(
      '$_frankfurterBase/rates?base=$base&quotes=$target&from=$startStr&to=$endStr',
    );
    final response = await _httpClient.get(uri);

    if (response.statusCode != 200) {
      throw const HistoricalRateFetchException();
    }

    final contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('application/json')) {
      throw const HistoricalRateFetchException();
    }

    try {
      final data = json.decode(response.body);
      final ratesMap = <String, double>{};

      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic> &&
              entry.containsKey('date') &&
              entry.containsKey('rate')) {
            ratesMap[entry['date'] as String] = (entry['rate'] as num)
                .toDouble();
          }
        }
      }

      return ratesMap;
    } catch (_) {
      throw const HistoricalRateFetchException();
    }
  }

  Future<Map<String, dynamic>> _fetchJson(Uri uri) async {
    final response = await _httpClient.get(uri);

    if (response.statusCode != 200) {
      throw const RateFetchException();
    }

    final contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('application/json') &&
        !contentType.contains('text/json')) {
      throw const RateFetchException();
    }

    try {
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const RateFetchException();
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
