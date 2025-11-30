// lib/models/entry.dart
import 'dart:convert';

class Entry {
  String id;
  String dateIso; // YYYY-MM-DD (key)
  String text;
  String mood; // emoji or mood key
  DateTime createdAt;

  Entry({
    required this.id,
    required this.dateIso,
    required this.text,
    required this.mood,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dateIso': dateIso,
      'text': text,
      'mood': mood,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Entry.fromMap(Map<String, dynamic> m) {
    return Entry(
      id: m['id'] as String,
      dateIso: m['dateIso'] as String,
      text: m['text'] as String,
      mood: m['mood'] as String,
      createdAt: DateTime.parse(m['createdAt'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory Entry.fromJson(String s) => Entry.fromMap(json.decode(s));
}
