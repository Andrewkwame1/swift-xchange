// Typed failures, so callers can react to a specific cause with `on X` rather
// than string-matching a generic Exception. ConverterViewModel uses this to
// distinguish an unsupported pair (retrying will not help) from a transport
// failure (retrying might).
//
// NOTE: SECURITY.md documents these as extending a shared `AppException` base
// class with a `message` field. That base class does not exist here — each
// type implements Exception independently. The docs describe an intended
// design that was never built; this file is what actually ships.

class CurrencyNotSupportedException implements Exception {
  final String from;
  final String to;
  const CurrencyNotSupportedException(this.from, this.to);
  @override
  String toString() => 'Currency pair not supported: $from to $to';
}

// Deliberately vague: this string can surface near the UI, and naming the
// failing host or status code would leak internals to no user benefit.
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

// DEAD CODE: declared but never thrown or caught anywhere in lib/.
// StorageService.getConversions() swallows corruption and returns an empty
// list instead. Either wire this up there, or delete it.
class DataCorruptionException implements Exception {
  final String message;
  const DataCorruptionException([this.message = 'Local data is corrupted']);
  @override
  String toString() => message;
}
