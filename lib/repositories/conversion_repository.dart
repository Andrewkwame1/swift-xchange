import '../models/conversion_record.dart';
import '../services/storage_service.dart';

/// Single source of truth for saved conversions.
///
/// Like CurrencyRepository this is a thin pass-through, and for the same
/// reason: it is the seam that lets FakeConversionRepository stand in during
/// tests, and the place a different storage engine would be swapped in
/// without any ViewModel noticing.
///
/// Note the asymmetry — getAll() is synchronous because Hive reads from an
/// already-open box in memory, while writes are async.
class ConversionRepository {
  final StorageService _storageService;

  ConversionRepository({required this._storageService});

  List<ConversionRecord> getAll() {
    return _storageService.getConversions();
  }

  Future<void> save(ConversionRecord record) async {
    await _storageService.saveConversion(record);
  }

  Future<void> delete(String id) async {
    await _storageService.deleteConversion(id);
  }

  Future<void> clearAll() async {
    await _storageService.clearConversions();
  }
}
