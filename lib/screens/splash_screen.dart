import 'package:flutter/material.dart';
import 'home_screen.dart';

// [SCREEN 1] Splash Screen — shown on app launch for 2 seconds
// Uses StatefulWidget because it triggers a timed navigation side-effect
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to HomeScreen after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        // [NAVIGATION] Replace splash with home so back button doesn't return here
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // StatelessWidget-style build — no dynamic state needed in UI
    return Scaffold(
      backgroundColor: Colors.deepPurple,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.track_changes, size: 80, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              'Habit Tracker',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Build better habits, one day at a time',
              style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8)),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
