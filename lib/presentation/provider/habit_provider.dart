// lib/presentation/provider/habit_provider.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/habit.dart';
import '../../data/repositories/habit_repository_impl.dart';

class HabitProvider with ChangeNotifier {
  final HabitRepository _repository = HabitRepositoryImpl();
  List<Habit> _habits = [];

  List<Habit> get habits => _habits;

  HabitProvider() {
    loadHabits();
  }

  Future<void> loadHabits() async {
    _habits = await _repository.getHabits();
    notifyListeners();
  }

  Future<void> addHabit(String title) async {
    final newHabit = Habit(id: const Uuid().v4(), title: title);
    _habits.add(newHabit);
    await _repository.saveHabits(_habits);
    notifyListeners();
  }

  Future<void> toggleHabit(String id) async {
    _habits = _habits.map((h) {
      if (h.id == id) return h.toggleToday();
      return h;
    }).toList();
    await _repository.saveHabits(_habits);
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    await _repository.saveHabits(_habits);
    notifyListeners();
  }
}