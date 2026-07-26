class CurrencyNotSupportedException implements Exception {
  final String from;
  final String to;
  const CurrencyNotSupportedException(this.from, this.to);
  @override
  String toString() => 'Currency pair not supported: $from to $to';
}

class RateFetchException implements Exception {
  const RateFetchException();
  @override
  String toString() => 'Failed to fetch exchange rate';
}

class HistoricalRateFetchException implements Exception {
  const HistoricalRateFetchException();
  @override
  String toString() => 'Failed to fetch historical rates';
}

class DataCorruptionException implements Exception {
  final String message;
  const DataCorruptionException([this.message = 'Local data is corrupted']);
  @override
  String toString() => message;
}
