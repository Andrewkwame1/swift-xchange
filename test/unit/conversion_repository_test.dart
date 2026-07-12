import 'package:flutter_test/flutter_test.dart';
import '../fakes/fake_conversion_repository.dart';
import '../fakes/test_data.dart';

void main() {
  group('ConversionRepository', () {
    late FakeConversionRepository repository;

    setUp(() {
      repository = FakeConversionRepository();
    });

    group('getAll', () {
      test('returns empty list initially', () {
        expect(repository.getAll(), isEmpty);
      });

      test('returns all saved records', () async {
        await repository.save(kSampleRecord);
        await repository.save(kSampleRecord2);

        final records = repository.getAll();
        expect(records.length, 2);
      });

      test('throws when shouldFail is true', () {
        repository.shouldFail = true;
        expect(() => repository.getAll(), throwsException);
      });
    });

    group('save', () {
      test('adds record to the list', () async {
        await repository.save(kSampleRecord);
        expect(repository.getAll().length, 1);
      });

      test('inserts new record at the beginning', () async {
        await repository.save(kSampleRecord);
        await repository.save(kSampleRecord2);

        final records = repository.getAll();
        expect(records.first.id, kSampleRecord2.id);
      });

      test('throws when shouldFail is true', () {
        repository.shouldFail = true;
        expect(() => repository.save(kSampleRecord), throwsException);
      });
    });

    group('delete', () {
      test('removes record by id', () async {
        await repository.save(kSampleRecord);
        await repository.save(kSampleRecord2);
        await repository.delete(kSampleRecord.id);

        final records = repository.getAll();
        expect(records.length, 1);
        expect(records.first.id, kSampleRecord2.id);
      });

      test('does nothing for non-existent id', () async {
        await repository.save(kSampleRecord);
        await repository.delete('non-existent-id');

        expect(repository.getAll().length, 1);
      });
    });

    group('clearAll', () {
      test('removes all records', () async {
        await repository.save(kSampleRecord);
        await repository.save(kSampleRecord2);
        await repository.save(kSampleRecord3);
        await repository.clearAll();

        expect(repository.getAll(), isEmpty);
      });
    });
  });
}
