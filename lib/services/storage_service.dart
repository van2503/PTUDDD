import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class StorageService {
  static const String key = "notes";

  // Load notes
  static Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);

    if (data == null) return [];

    List list = jsonDecode(data);

    return list.map((e) => Note.fromJson(e)).toList();
  }

  // Save notes
  static Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();

    String json =
        jsonEncode(notes.map((e) => e.toJson()).toList());

    await prefs.setString(key, json);
  }
}