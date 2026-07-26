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

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromCurrency': fromCurrency,
        'toCurrency': toCurrency,
        'amount': amount,
        'result': result,
        'rate': rate,
        'timestamp': timestamp.toIso8601String(),
      };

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