import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/conversion_record.dart';

class StorageService {
  static const String _boxName = 'conversions';
  static const String _key = 'conversion_list';
  static const String _themeKey = 'theme_mode';

  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  void saveThemeMode(String mode) {
    _box.put(_themeKey, mode);
  }

  String? getThemeMode() {
    return _box.get(_themeKey) as String?;
  }

  Future<void> saveConversion(ConversionRecord record) async {
    final records = getConversions();
    records.insert(0, record);
    final jsonList = records.map((r) => r.toJson()).toList();
    await _box.put(_key, jsonEncode(jsonList));
  }

  List<ConversionRecord> getConversions() {
    final data = _box.get(_key);
    if (data == null) return [];
    final jsonList = jsonDecode(data as String) as List;
    return jsonList
        .map((e) => ConversionRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteConversion(String id) async {
    final records = getConversions();
    records.removeWhere((r) => r.id == id);
    final jsonList = records.map((r) => r.toJson()).toList();
    await _box.put(_key, jsonEncode(jsonList));
  }

  Future<void> clearConversions() async {
    await _box.delete(_key);
  }
}
