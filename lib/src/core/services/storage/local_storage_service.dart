import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight persistent storage wrapper backed by SharedPreferences
/// (100% Flutter Web compatible).
class LocalStorageService {
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> saveJson(String key, Object value) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(value));
  }

  Future<dynamic> readJson(String key) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> remove(String key) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
