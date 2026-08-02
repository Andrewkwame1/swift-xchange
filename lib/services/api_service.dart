import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/app_exceptions.dart';
import 'pinned_http_client.dart';

/// Talks to two different rate providers, because they solve two different
/// problems:
///
///   * Latest rates come from the Fawaz Ahmed currency-api, served over the
///     jsDelivr CDN. Edge-cached, so it is usually faster than an origin API.
///   * Historical series come from Frankfurter v2, because the CDN provider
///     publishes daily snapshots rather than a queryable date range, and the
///     trend chart needs a whole range in a single request.
///
/// NOTE: README.md and TECHNICAL_GUIDE.md still describe a single Frankfurter
/// v1 source. They are out of date; this file is authoritative.
class ApiService {
  static const String _fawazBase =
      'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1';

  // Independent mirror of the same dataset. Used automatically when the
  // primary CDN fails, so a single provider outage does not blank the app.
  static const String _fawazFallback =
      'https://latest.currency-api.pages.dev/v1';

  static const String _frankfurterBase = 'https://api.frankfurter.dev/v2';

  static final _currencyCodePattern = RegExp(r'^[A-Z]{3}$');

  final http.Client _httpClient;

  // The client is injectable so tests can supply a stub and never touch the
  // network. Production falls back to PinnedHttpClient, which enforces the
  // host allowlist.
  ApiService({http.Client? httpClient})
    : _httpClient = httpClient ?? PinnedHttpClient.production();

  // Validating here, rather than trusting the caller, keeps malformed input
  // from ever reaching URL construction.
  static bool isValidCurrencyCode(String code) =>
      _currencyCodePattern.hasMatch(code);

  Future<Map<String, double>> getLatestRates({
    required String base,
    List<String>? symbols,
  }) async {
    if (!isValidCurrencyCode(base)) {
      throw const RateFetchException();
    }

    // This provider keys everything by lowercase code.
    final baseLower = base.toLowerCase();
    final uri = Uri.parse('$_fawazBase/currencies/$baseLower.json');

    // The failover that makes the app resilient: if the primary CDN is
    // unreachable or returns anything unusable, retry the mirror once.
    // Callers above never learn which source answered.
    Map<String, dynamic> data;
    try {
      data = await _fetchJson(uri);
    } catch (_) {
      final fallbackUri = Uri.parse(
        '$_fawazFallback/currencies/$baseLower.json',
      );
      data = await _fetchJson(fallbackUri);
    }

    // A 200 response with the wrong shape is still a failure. Treat a missing
    // base key as a fetch error rather than letting a null propagate upward.
    final baseRates = data[baseLower] as Map<String, dynamic>?;
    if (baseRates == null) {
      throw const RateFetchException();
    }

    if (symbols != null && symbols.isNotEmpty) {
      final filtered = <String, double>{};
      for (final symbol in symbols) {
        // Skip rather than throw: one bad symbol in a batch should not
        // discard the other results the caller asked for.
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

    // Guards against a captive portal or error page being parsed as data:
    // those return HTML with a 200, which would otherwise reach json.decode.
    final contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('application/json')) {
      throw const HistoricalRateFetchException();
    }

    try {
      final data = json.decode(response.body);
      final ratesMap = <String, double>{};

      // Entries missing 'date' or 'rate' are skipped instead of aborting the
      // whole series, so one malformed row cannot empty the chart.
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

  // Single choke point for every request to the CDN providers, so the status,
  // content-type and decode checks cannot be forgotten at a call site.
  Future<Map<String, dynamic>> _fetchJson(Uri uri) async {
    final response = await _httpClient.get(uri);

    if (response.statusCode != 200) {
      throw const RateFetchException();
    }

    // jsDelivr serves this file as text/json rather than application/json,
    // so both are accepted here.
    final contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('application/json') &&
        !contentType.contains('text/json')) {
      throw const RateFetchException();
    }

    // Any decode failure becomes a typed exception. Raw parser errors would
    // otherwise surface in the UI and leak internal detail.
    try {
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const RateFetchException();
    }
  }

  // Frankfurter expects YYYY-MM-DD. Built by hand rather than with intl to
  // keep this service free of formatting dependencies.
  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
