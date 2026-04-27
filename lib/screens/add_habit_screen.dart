import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/notification_service.dart';

// [SCREEN 3] Add Habit Screen — form to create a new habit with optional reminder
// Uses StatefulWidget to manage form input and time picker state
class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _habitController = TextEditingController();
  TimeOfDay? _reminderTime; // Optional daily reminder time

  @override
  void dispose() {
    _habitController.dispose();
    super.dispose();
  }

  // Open time picker for reminder selection
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  // [USER INTERACTION] Validate input, schedule notification, return Habit to HomeScreen
  Future<void> _saveHabit() async {
    final name = _habitController.text.trim();
    if (name.isEmpty) {
      // [SNACKBAR] Feedback for empty input
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    final habit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      createdAt: DateTime.now(),
    );

    // Schedule daily notification if user picked a reminder time
    if (_reminderTime != null) {
      await NotificationService.scheduleReminder(
        id: habit.id.hashCode,
        habitName: habit.name,
        hour: _reminderTime!.hour,
        minute: _reminderTime!.minute,
      );
    }

    // [NAVIGATION] Return the new Habit object to HomeScreen via Navigator.pop()
    if (mounted) Navigator.pop(context, habit);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Habit'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // [FORM INPUT] Habit name text field
            TextField(
              controller: _habitController,
              decoration: const InputDecoration(
                labelText: 'Habit Name',
                hintText: 'e.g. Drink 8 glasses of water',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),

            // Reminder time picker row
            Row(
              children: [
                const Icon(Icons.alarm, color: Colors.deepPurple),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _reminderTime == null
                        ? 'No reminder set'
                        : 'Reminder at ${_reminderTime!.format(context)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                TextButton(
                  onPressed: _pickTime,
                  child: Text(_reminderTime == null ? 'Set Reminder' : 'Change'),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Save button
            ElevatedButton.icon(
              onPressed: _saveHabit,
              icon: const Icon(Icons.save),
              label: const Text('Save Habit'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
