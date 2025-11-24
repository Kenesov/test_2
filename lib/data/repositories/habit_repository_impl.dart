// lib/data/repositories/habit_repository_impl.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/habit.dart';

abstract class HabitRepository {
  Future<List<Habit>> getHabits();
  Future<void> saveHabits(List<Habit> habits);
}

class HabitRepositoryImpl implements HabitRepository {
  final String key = 'habits_key';

  @override
  Future<List<Habit>> getHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(key);
    if (jsonString == null) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => Habit.fromJson(e)).toList();
  }

  @override
  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(habits.map((h) => h.toJson()).toList());
    await prefs.setString(key, jsonString);
  }
}