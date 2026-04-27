import 'package:flutter/material.dart';
import '../services/quote_service.dart';

// [SCREEN 5] Motivational Quote Screen — fetches and displays a random quote
// Uses StatefulWidget to manage loading, error, and data states
class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  Quote? _quote;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchQuote(); // Auto-fetch on screen open
  }

  // [NETWORKING] Fetch quote from API with loading and error state management
  Future<void> _fetchQuote() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final quote = await QuoteService.fetchQuote();
      setState(() => _quote = quote);
    } catch (e) {
      // [ERROR HANDLING] Show user-friendly error message
      setState(() => _error = 'Could not load quote. Check your connection.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Motivation'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: _isLoading
              // [LOADING INDICATOR] Shown while API call is in progress
              ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.deepPurple),
                    SizedBox(height: 16),
                    Text('Fetching your quote...'),
                  ],
                )
              : _error != null
                  // [ERROR STATE] Display error with retry option
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(_error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _fetchQuote,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    )
                  // [DATA DISPLAY] Show the fetched quote
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.format_quote,
                            size: 60, color: Colors.deepPurple),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: Colors.deepPurple.shade200),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '"${_quote!.content}"',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontStyle: FontStyle.italic,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '— ${_quote!.author}',
                                style: TextStyle(
                                  color: Colors.deepPurple.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Fetch another quote
                        ElevatedButton.icon(
                          onPressed: _fetchQuote,
                          icon: const Icon(Icons.refresh),
                          label: const Text('New Quote'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 12),
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
