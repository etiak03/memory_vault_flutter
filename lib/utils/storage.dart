// lib/utils/storage.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/entry.dart';

class Storage {
  static const String entriesKey = 'mv_entries';
  static const String pinKey = 'mv_pin';

  // entries is a map dateIso -> json string of Entry
  static Future<Map<String, Entry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(entriesKey);
    if (raw == null) return {};
    final Map<String, dynamic> map = json.decode(raw);
    return map.map((k, v) => MapEntry(k, Entry.fromJson(v as String)));
  }

  static Future<void> saveEntries(Map<String, Entry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, String> map =
        entries.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(entriesKey, json.encode(map));
  }

  static Future<String?> loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(pinKey);
  }

  static Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(pinKey, pin);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(entriesKey);
    await prefs.remove(pinKey);
  }
}
