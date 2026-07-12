import 'package:swit_xchange/models/conversion_record.dart';
import 'package:swit_xchange/repositories/conversion_repository.dart';

class FakeConversionRepository implements ConversionRepository {
  final List<ConversionRecord> _records = [];
  bool shouldFail;

  FakeConversionRepository({this.shouldFail = false});

  @override
  List<ConversionRecord> getAll() {
    if (shouldFail) throw Exception('Storage error');
    return List.unmodifiable(_records);
  }

  void saveSync(ConversionRecord record) {
    _records.insert(0, record);
  }

  @override
  Future<void> save(ConversionRecord record) async {
    if (shouldFail) throw Exception('Storage error');
    _records.insert(0, record);
  }

  @override
  Future<void> delete(String id) async {
    if (shouldFail) throw Exception('Storage error');
    _records.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> clearAll() async {
    if (shouldFail) throw Exception('Storage error');
    _records.clear();
  }
}
