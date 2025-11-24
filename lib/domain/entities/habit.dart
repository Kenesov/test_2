// lib/domain/entities/habit.dart
import 'package:flutter/material.dart';

class Habit {
  final String id;
  final String title;
  final List<bool> completedDays; // 0-6: Dushanba - Yakshanba
  final Color color; // Har bir odatga oʻziga xos rang

  Habit({
    required this.id,
    required this.title,
    List<bool>? completedDays,
    Color? color,
  })  : completedDays = completedDays ?? List.filled(7, false),
        color = color ??
            Colors.primaries[DateTime.now().millisecondsSinceEpoch % Colors.primaries.length];

  bool get isCompletedToday {
    final int today = DateTime.now().weekday - 1; // 0 = Dushanba
    return completedDays[today];
  }

  int get currentStreak {
    int streak = 0;
    final int today = DateTime.now().weekday - 1;
    for (int i = 0; i < 7; i++) {
      int index = (today - i) % 7;
      if (index < 0) index += 7;
      if (completedDays[index]) {
        streak++;
      } else if (i != 0) {
        break;
      }
    }
    return streak;
  }

  double get weeklyCompletionRate {
    final completed = completedDays.where((e) => e).length;
    return completed / 7;
  }

  List<double> get weeklyData {
    return completedDays.map((done) => done ? 1.0 : 0.0).toList();
  }

  Habit toggleToday() {
    final int today = DateTime.now().weekday - 1;
    final newList = List<bool>.from(completedDays);
    newList[today] = !newList[today];
    return Habit(id: id, title: title, completedDays: newList, color: color);
  }

  Habit copyWith({String? title, List<bool>? completedDays, Color? color}) {
    return Habit(
      id: id,
      title: title ?? this.title,
      completedDays: completedDays ?? this.completedDays,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'completedDays': completedDays,
    'color': color.value,
  };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'],
    title: json['title'],
    completedDays: List<bool>.from(json['completedDays']),
    color: Color(json['color']),
  );
}