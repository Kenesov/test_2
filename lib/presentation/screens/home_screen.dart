// lib/presentation/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/habit.dart';
import '../provider/habit_provider.dart';
import '../widgets/week_chart.dart';

class HomeScreen extends StatelessWidget {
  final TextEditingController _controller = TextEditingController();

  HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text("My Habits", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => _toggleTheme(context),
          ),
        ],
      ),
      body: Consumer<HabitProvider>(
        builder: (context, provider, child) {
          final habits = provider.habits;

          if (habits.isEmpty) {
            return _buildEmptyState(isDark);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: habits.length,
            itemBuilder: (ctx, i) {
              final habit = habits[i];
              return _buildHabitCard(context, habit, provider);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        label: const Text("Yangi odat"),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHabitCard(BuildContext context, Habit habit, HabitProvider provider) {
    final bool isDone = habit.isCompletedToday;
    final int streak = habit.currentStreak;
    final double percent = habit.weeklyCompletionRate;

    return Card(
      elevation: 8,
      shadowColor: habit.color.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [habit.color.withOpacity(0.1), habit.color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      habit.title,
                      style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => provider.toggleHabit(habit.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? habit.color : habit.color.withOpacity(0.2),
                        boxShadow: [
                          BoxShadow(
                            color: habit.color.withOpacity(0.4),
                            blurRadius: isDone ? 12 : 0,
                            spreadRadius: isDone ? 4 : 0,
                          ),
                        ],
                      ),
                      child: Icon(
                        isDone ? Icons.check : Icons.circle_outlined,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildInfoChip("Streak", "$streak kun", Icons.local_fire_department, habit.color),
                  const SizedBox(width: 12),
                  _buildInfoChip("Haftalik", "${(percent * 100).toInt()}%", Icons.show_chart, habit.color),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 100,
                child: WeekChart(data: habit.weeklyData, color: habit.color),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => provider.deleteHabit(habit.id),
                  icon: const Icon(Icons.delete, size: 18),
                  label: const Text("Oʻchirish"),
                  style: TextButton.styleFrom(foregroundColor: Colors.red[400]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Yangi odat qoʻshish"),
        content: TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: "Masalan: Ertalab 5 da turish",
            border: const OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Bekor")),
          ElevatedButton(
            onPressed: () {
              if (_controller.text.trim().isNotEmpty) {
                Provider.of<HabitProvider>(context, listen: false)
                    .addHabit(_controller.text.trim());
                _controller.clear();
                Navigator.pop(ctx);
              }
            },
            child: const Text("Qoʻshish"),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            "Hozircha hech qanday odat yoʻq",
            style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 10),
          Text("Pastdagi tugmani bosing va boshlang!", style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  void _toggleTheme(BuildContext context) {
    // Agar xohlasangiz, bu joyga shared_preferences orqali saqlab qoʻyish mumkin
    final theme = Theme.of(context);
    final ThemeData newTheme;
    if (theme.brightness == Brightness.dark) {
      newTheme = ThemeData.light();
    } else {
      newTheme = ThemeData.dark();
    }
    // Bu oddiy misol — real loyihada Riverpod yoki get_it bilan yaxshiroq qilinadi
  }
}