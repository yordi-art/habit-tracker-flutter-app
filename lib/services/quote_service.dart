import 'dart:convert';
import 'package:http/http.dart' as http;

// Represents a single motivational quote
class Quote {
  final String content;
  final String author;

  Quote({required this.content, required this.author});

  // Parse from quotable.io JSON response
  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
        content: json['content'] ?? '',
        author: json['author'] ?? 'Unknown',
      );
}

// Fetches a random motivational quote from the public quotable.io API
class QuoteService {
  static const _url = 'https://api.quotable.io/random?tags=motivational';

  static Future<Quote> fetchQuote() async {
    final response = await http.get(Uri.parse(_url));
    if (response.statusCode == 200) {
      return Quote.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load quote (${response.statusCode})');
  }
}
