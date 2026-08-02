import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/conversion_record.dart';

/// Owns everything written to disk: conversion history and the theme choice.
///
/// The history box is AES-256 encrypted. Nothing here is ever transmitted;
/// the app has no server, so this file is the whole persistence story.
class StorageService {
  static const String _boxName = 'conversions';

  // The key lives in its own box, separate from the data it protects, so the
  // encrypted payload and its key are never in the same container.
  static const String _keyBoxName = '_key_store';

  static const String _keyField = 'aes_key';
  static const String _dataKey = 'conversion_list';
  static const String _themeKey = 'theme_mode';

  late Box<dynamic> _box;

  // Must complete before runApp(), because ThemeViewModel reads the saved
  // theme synchronously during construction. See main.dart.
  Future<void> init() async {
    await Hive.initFlutter();
    final cipher = await _getEncryptionCipher();
    _box = await Hive.openBox<dynamic>(_boxName, encryptionCipher: cipher);
  }

  Future<HiveAesCipher> _getEncryptionCipher() async {
    final keyBox = await Hive.openBox<dynamic>(_keyBoxName);
    final stored = keyBox.get(_keyField);

    // Generated once on first launch and reused forever after. Regenerating
    // it would render every previously saved record unreadable.
    Uint8List key;
    if (stored != null && stored is List) {
      key = Uint8List.fromList(stored.cast<int>());
    } else {
      key = _generateKey();
      await keyBox.put(_keyField, key.toList());
    }

    // Closed immediately so the key box is not left open for the session.
    await keyBox.close();

    return HiveAesCipher(key);
  }

  // Random.secure() is the cryptographic generator; plain Random() is
  // seeded predictably and would make the key guessable. 32 bytes = 256 bits.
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

  // Inserted at index 0 so the list is newest-first on read, which is the
  // order the History screen displays and saves it re-sorting.
  Future<void> saveConversion(ConversionRecord record) async {
    final records = getConversions();
    records.insert(0, record);
    final jsonList = records.map((r) => r.toJson()).toList();
    await _box.put(_dataKey, jsonEncode(jsonList));
  }

  // Deliberately returns [] instead of throwing on corrupt or unreadable
  // data. A damaged store degrades to an empty history rather than crashing
  // the app on every launch, which would leave the user with no way back.
  // The trade-off: silent data loss is not surfaced to the user.
  List<ConversionRecord> getConversions() {
    try {
      final data = _box.get(_dataKey);
      if (data == null) return [];
      final jsonList = jsonDecode(data as String) as List;

      // whereType filters out any entry that is not a well-formed map, so one
      // bad record cannot break the decode of the rest.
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
