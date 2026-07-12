import '../models/conversion_record.dart';
import '../services/storage_service.dart';

class ConversionRepository {
  final StorageService _storageService;

  ConversionRepository({required StorageService storageService})
      : _storageService = storageService; // ignore: prefer_initializing_formals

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
