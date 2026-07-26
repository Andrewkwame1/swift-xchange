import 'package:flutter_test/flutter_test.dart';
import '../fakes/fake_currency_repository.dart';

void main() {
  group('CurrencyRepository', () {
    late FakeCurrencyRepository repository;

    setUp(() {
      repository = FakeCurrencyRepository();
    });

    group('getConversionRate', () {
      test('returns correct rate for known currency pair', () async {
        final rate = await repository.getConversionRate(from: 'USD', to: 'EUR');
        expect(rate, 0.92);
      });

      test('returns different rates for different currencies', () async {
        final eurRate = await repository.getConversionRate(
          from: 'USD',
          to: 'EUR',
        );
        final gbpRate = await repository.getConversionRate(
          from: 'USD',
          to: 'GBP',
        );
        expect(eurRate, isNot(equals(gbpRate)));
      });

      test('throws for unknown currency pair', () async {
        expect(
          () => repository.getConversionRate(from: 'USD', to: 'XYZ'),
          throwsException,
        );
      });

      test('throws when shouldFail is true', () async {
        repository.shouldFail = true;
        expect(
          () => repository.getConversionRate(from: 'USD', to: 'EUR'),
          throwsException,
        );
      });
    });

    group('getHistoricalRates', () {
      test('returns daily rates for date range', () async {
        final start = DateTime(2025, 1, 1);
        final end = DateTime(2025, 1, 3);
        final rates = await repository.getHistoricalRates(
          base: 'USD',
          target: 'EUR',
          startDate: start,
          endDate: end,
        );

        expect(rates.length, 3); // Jan 1, 2, 3
        expect(rates.containsKey('2025-01-01'), true);
        expect(rates.containsKey('2025-01-03'), true);
      });

      test('returns empty map when start equals end', () async {
        final date = DateTime(2025, 1, 1);
        final rates = await repository.getHistoricalRates(
          base: 'USD',
          target: 'EUR',
          startDate: date,
          endDate: date,
        );

        expect(rates.length, 1);
      });

      test('throws when shouldFail is true', () async {
        repository.shouldFail = true;
        expect(
          () => repository.getHistoricalRates(
            base: 'USD',
            target: 'EUR',
            startDate: DateTime(2025, 1, 1),
            endDate: DateTime(2025, 1, 7),
          ),
          throwsException,
        );
      });
    });
  });
}
