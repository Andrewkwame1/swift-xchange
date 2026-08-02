/// One saved conversion. Stored as JSON inside the encrypted Hive box, so
/// both directions of serialisation live here alongside the fields.
///
/// `rate` is kept as well as `result` on purpose: the result alone cannot be
/// audited later, and a stored rate lets a past conversion be re-checked
/// without another network call.
class ConversionRecord {
  final String id;
  final String fromCurrency;
  final String toCurrency;
  final double amount;
  final double result;
  final double rate;
  final DateTime timestamp;

  ConversionRecord({
    required this.id,
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.result,
    required this.rate,
    required this.timestamp,
  });

  // ISO 8601 for the timestamp: sortable as a plain string and unambiguous
  // across time zones, unlike a locale-formatted date.
  Map<String, dynamic> toJson() => {
    'id': id,
    'fromCurrency': fromCurrency,
    'toCurrency': toCurrency,
    'amount': amount,
    'result': result,
    'rate': rate,
    'timestamp': timestamp.toIso8601String(),
  };

  // Every field falls back to a default rather than throwing. A single record
  // written by an older build, or partially corrupted, degrades into a
  // readable row instead of taking down the whole history load.
  factory ConversionRecord.fromJson(Map<String, dynamic> json) {
    return ConversionRecord(
      id: json['id'] as String? ?? '',
      fromCurrency: json['fromCurrency'] as String? ?? 'USD',
      toCurrency: json['toCurrency'] as String? ?? 'EUR',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      result: (json['result'] as num?)?.toDouble() ?? 0.0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      timestamp: _parseTimestamp(json['timestamp']),
    );
  }

  // Falls back to now() on an unparseable value. The record keeps its place
  // in the list, but note the trade-off: a corrupted timestamp silently
  // becomes "today" and will group under Today in the History screen.
  static DateTime _parseTimestamp(dynamic value) {
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }
}
