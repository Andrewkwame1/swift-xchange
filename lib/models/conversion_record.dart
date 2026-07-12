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

  factory ConversionRecord.fromJson(Map<String, dynamic> json) =>
      ConversionRecord(
        id: json['id'] as String,
        fromCurrency: json['fromCurrency'] as String,
        toCurrency: json['toCurrency'] as String,
        amount: (json['amount'] as num).toDouble(),
        result: (json['result'] as num).toDouble(),
        rate: (json['rate'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
