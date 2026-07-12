import 'package:swit_xchange/models/conversion_record.dart';

final kSampleRecord = ConversionRecord(
  id: 'test-id-1',
  fromCurrency: 'USD',
  toCurrency: 'EUR',
  amount: 100.0,
  result: 92.0,
  rate: 0.92,
  timestamp: DateTime(2025, 1, 15, 10, 30),
);

final kSampleRecord2 = ConversionRecord(
  id: 'test-id-2',
  fromCurrency: 'GBP',
  toCurrency: 'JPY',
  amount: 50.0,
  result: 7475.0,
  rate: 149.5,
  timestamp: DateTime(2025, 1, 16, 14, 0),
);

final kSampleRecord3 = ConversionRecord(
  id: 'test-id-3',
  fromCurrency: 'EUR',
  toCurrency: 'CAD',
  amount: 200.0,
  result: 272.0,
  rate: 1.36,
  timestamp: DateTime(2025, 1, 17, 9, 15),
);
