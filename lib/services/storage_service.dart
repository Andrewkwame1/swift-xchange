import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/conversion_record.dart';

class StorageService {
  static const String _boxName = 'conversions';
  static const String _keyBoxName = '_key_store';
  static const String _keyField = 'aes_key';
  static const String _dataKey = 'conversion_list';
  static const String _themeKey = 'theme_mode';

  late Box<dynamic> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    final cipher = await _getEncryptionCipher();
    _box = await Hive.openBox<dynamic>(_boxName, encryptionCipher: cipher);
  }

  Future<HiveAesCipher> _getEncryptionCipher() async {
    final keyBox = await Hive.openBox<dynamic>(_keyBoxName);
    final stored = keyBox.get(_keyField);

    Uint8List key;
    if (stored != null && stored is List) {
      key = Uint8List.fromList(stored.cast<int>());
    } else {
      key = _generateKey();
      await keyBox.put(_keyField, key.toList());
    }
    await keyBox.close();

    return HiveAesCipher(key);
  }

  Uint8List _generateKey() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
  }

  void saveThemeMode(String mode) {
    _box.put(_themeKey, mode);
  }

  String? getThemeMode() {
    try {
      return _box.get(_themeKey) as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveConversion(ConversionRecord record) async {
    final records = getConversions();
    records.insert(0, record);
    final jsonList = records.map((r) => r.toJson()).toList();
    await _box.put(_dataKey, jsonEncode(jsonList));
  }

  List<ConversionRecord> getConversions() {
    try {
      final data = _box.get(_dataKey);
      if (data == null) return [];
      final jsonList = jsonDecode(data as String) as List;
      return jsonList
          .whereType<Map<String, dynamic>>()
          .map((e) => ConversionRecord.fromJson(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> deleteConversion(String id) async {
    final records = getConversions();
    records.removeWhere((r) => r.id == id);
    final jsonList = records.map((r) => r.toJson()).toList();
    await _box.put(_dataKey, jsonEncode(jsonList));
  }

  Future<void> clearConversions() async {
    await _box.delete(_dataKey);
  }
}
