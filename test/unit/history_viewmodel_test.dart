import 'package:flutter_test/flutter_test.dart';
import 'package:swit_xchange/viewmodels/history_viewmodel.dart';
import '../fakes/fake_conversion_repository.dart';
import '../fakes/test_data.dart';

void main() {
  group('HistoryViewModel', () {
    late FakeConversionRepository conversionRepo;
    late HistoryViewModel viewModel;

    setUp(() {
      conversionRepo = FakeConversionRepository();
    });

    tearDown(() {
      viewModel.dispose();
    });

    HistoryViewModel createViewModel() {
      return HistoryViewModel(conversionRepository: conversionRepo);
    }

    test('initial state loads empty history', () async {
      viewModel = createViewModel();
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.isEmpty, true);
      expect(viewModel.state.records, isEmpty);
    });

    test('loadHistory loads saved records', () async {
      await conversionRepo.save(kSampleRecord);
      await conversionRepo.save(kSampleRecord2);

      viewModel = createViewModel();
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.records.length, 2);
    });

    test('deleteRecord removes record by id', () async {
      await conversionRepo.save(kSampleRecord);
      await conversionRepo.save(kSampleRecord2);

      viewModel = createViewModel();
      await Future<void>.delayed(Duration.zero);

      await viewModel.deleteRecord(kSampleRecord.id);

      expect(viewModel.state.records.length, 1);
      expect(viewModel.state.records.first.id, kSampleRecord2.id);
    });

    test('clearAll removes all records', () async {
      await conversionRepo.save(kSampleRecord);
      await conversionRepo.save(kSampleRecord2);
      await conversionRepo.save(kSampleRecord3);

      viewModel = createViewModel();
      await Future<void>.delayed(Duration.zero);

      await viewModel.clearAll();

      expect(viewModel.state.isEmpty, true);
      expect(viewModel.state.records, isEmpty);
    });

    test('loadHistory updates isLoading during loading', () async {
      viewModel = createViewModel();

      final states = <bool>[];
      viewModel.addListener(() {
        states.add(viewModel.state.isLoading);
      });

      viewModel.loadHistory();
      await Future<void>.delayed(Duration.zero);

      expect(states, contains(true));
    });
  });
}
