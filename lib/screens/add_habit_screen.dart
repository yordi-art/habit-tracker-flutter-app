import 'package:flutter/material.dart';


class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  // Controller to read the text the user types in the TextField
  final TextEditingController _habitController = TextEditingController();

  // Clean up the controller when the screen is removed from memory
  @override
  void dispose() {
    _habitController.dispose();
    super.dispose();
  }

  // [USER INTERACTION] This method is called when the user taps "Save Habit"
  void _saveHabit() {
    final String habitName = _habitController.text.trim();

    // [VALIDATION] Check if the input is empty
    if (habitName.isEmpty) {
      // [SNACKBAR] Show feedback to the user when input is invalid
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit')),
      );
      return;
    }

    // [DATA RETURN] Send the habit name back to HomeScreen
    // HomeScreen will receive this value from Navigator.push() as a result
    Navigator.pop(context, habitName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Habit')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input field for the habit name
            TextField(
              controller: _habitController,
              decoration: const InputDecoration(
                labelText: 'Habit Name',
                hintText: 'e.g. Drink 8 glasses of water',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            // Save button — triggers validation and returns data
            ElevatedButton(
              onPressed: _saveHabit,
              child: const Text('Save Habit'),
            ),
          ],
        ),
      ),
    );
  }
}
