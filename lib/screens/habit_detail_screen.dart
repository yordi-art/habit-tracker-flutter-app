import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/notification_service.dart';

// [SCREEN 4] Habit Detail Screen — shows full details of a single habit
// Receives a Habit object passed from HomeScreen via Navigator.push()
// Uses StatefulWidget to allow inline name editing
class HabitDetailScreen extends StatefulWidget {
  final Habit habit; // [DATA PASSING] Received from HomeScreen

  const HabitDetailScreen({super.key, required this.habit});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  late TextEditingController _nameController;
  bool _isEditing = false;
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Save edited name back to the habit object (mutates in place, HomeScreen refreshes on pop)
  void _saveName() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      widget.habit.name = name;
      _isEditing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Habit name updated!')),
    );
  }

  Future<void> _pickAndSchedule() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? TimeOfDay.now(),
    );
    if (picked == null) return;
    setState(() => _reminderTime = picked);
    await NotificationService.scheduleReminder(
      id: widget.habit.id.hashCode,
      habitName: widget.habit.name,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reminder set for ${picked.format(context)}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Detail'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: habit.isCompleted ? Colors.green.shade100 : Colors.orange.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                habit.isCompleted ? '✅ Completed' : '⏳ In Progress',
                style: TextStyle(
                  color: habit.isCompleted ? Colors.green.shade800 : Colors.orange.shade800,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Habit name — editable inline
            Row(
              children: [
                Expanded(
                  child: _isEditing
                      ? TextField(
                          controller: _nameController,
                          autofocus: true,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Habit Name',
                          ),
                        )
                      : Text(
                          habit.name,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                ),
                IconButton(
                  icon: Icon(_isEditing ? Icons.check : Icons.edit),
                  color: Colors.deepPurple,
                  onPressed: _isEditing ? _saveName : () => setState(() => _isEditing = true),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Metadata rows
            _InfoRow(label: 'Created', value: _formatDate(habit.createdAt)),
            _InfoRow(label: 'Habit ID', value: habit.id),
            _InfoRow(
              label: 'Reminder',
              value: _reminderTime?.format(context) ?? 'Not set',
            ),
            const SizedBox(height: 32),

            // Schedule reminder button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _pickAndSchedule,
                icon: const Icon(Icons.alarm_add),
                label: const Text('Set / Update Reminder'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

// Small reusable StatelessWidget for label-value info rows
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label,
                style: const TextStyle(
                    color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }
}
