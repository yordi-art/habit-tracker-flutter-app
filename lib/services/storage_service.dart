import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';

// Handles all local persistence using SharedPreferences
class StorageService {
  static const _key = 'habits';

  // Load habits list from local storage
  static Future<List<Habit>> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw.map((e) => Habit.fromJson(jsonDecode(e))).toList();
  }

  // Save the full habits list to local storage
  static Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = habits.map((h) => jsonEncode(h.toJson())).toList();
    await prefs.setStringList(_key, encoded);
  }
}
