import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../widgets/habit_tile.dart';
import 'add_habit_screen.dart';
import 'habit_detail_screen.dart';
import 'quote_screen.dart';

// [SCREEN 2] Home Screen — displays the list of habits
// Uses StatefulWidget because the habit list changes at runtime
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Habit> _habits = [];

  @override
  void initState() {
    super.initState();
    _loadHabits(); // Load persisted habits on startup
  }

  // [DATA PERSISTENCE] Load habits from SharedPreferences
  Future<void> _loadHabits() async {
    final habits = await StorageService.loadHabits();
    setState(() => _habits = habits);
  }

  // [DATA PERSISTENCE] Save current habits list to SharedPreferences
  Future<void> _persist() => StorageService.saveHabits(_habits);

  // [NAVIGATION] Navigate to AddHabitScreen and receive the new habit back
  Future<void> _goToAddHabit() async {
    final result = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(builder: (_) => const AddHabitScreen()),
    );
    if (result != null) {
      setState(() => _habits.add(result));
      await _persist();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${result.name}" added!')),
        );
      }
    }
  }

  // Toggle habit completion and save
  Future<void> _toggleHabit(int index) async {
    setState(() => _habits[index].isCompleted = !_habits[index].isCompleted);
    await _persist();
  }

  // Delete habit with confirmation dialog
  Future<void> _deleteHabit(int index) async {
    final habit = _habits[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Delete "${habit.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      // Cancel any scheduled notification for this habit
      await NotificationService.cancelReminder(habit.id.hashCode);
      setState(() => _habits.removeAt(index));
      await _persist();
    }
  }

  // [NAVIGATION] Navigate to HabitDetailScreen, passing the habit object
  void _goToDetail(Habit habit) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HabitDetailScreen(habit: habit)),
    ).then((_) {
      // Refresh list when returning from detail (name may have changed)
      setState(() {});
      _persist();
    });
  }

  int get _completedCount => _habits.where((h) => h.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Habits'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          // Navigate to motivational quotes screen
          IconButton(
            icon: const Icon(Icons.format_quote),
            tooltip: 'Motivational Quote',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuoteScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress summary banner
          Container(
            width: double.infinity,
            color: Colors.deepPurple.shade50,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${_habits.length} habits',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Completed: $_completedCount / ${_habits.length}',
                  style: TextStyle(
                    color: Colors.deepPurple.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Habit list or empty state
          Expanded(
            child: _habits.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.playlist_add, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('No habits yet. Tap + to add one!',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _habits.length,
                    itemBuilder: (_, i) => HabitTile(
                      habit: _habits[i],
                      onToggle: () => _toggleHabit(i),
                      onDelete: () => _deleteHabit(i),
                      onTap: () => _goToDetail(_habits[i]),
                    ),
                  ),
          ),
        ],
      ),
      // FAB to add a new habit
      floatingActionButton: FloatingActionButton(
        onPressed: _goToAddHabit,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
