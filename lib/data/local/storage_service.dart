import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const _boxName = 'taqwa_tracker';

  late Box<String> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  Future<void> putJson(String key, Map<String, dynamic> value) async {
    await _box.put(key, jsonEncode(value));
  }

  Future<void> putJsonList(String key, List<Map<String, dynamic>> values) async {
    await _box.put(key, jsonEncode(values));
  }

  Map<String, dynamic>? getJson(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> getJsonList(String key) {
    final raw = _box.get(key);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<void> delete(String key) => _box.delete(key);

  List<String> keysWithPrefix(String prefix) {
    return _box.keys
        .whereType<String>()
        .where((k) => k.startsWith(prefix))
        .toList();
  }
}
