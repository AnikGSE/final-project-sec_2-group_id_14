import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyDgKhoRthvpF7JqDZMuKg7Mp4wvz5pvl6w';

  // Try these model names one by one until one works
  // Start with the first one, and if it doesn't work, try the next
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.0-pro-latest:generateContent';
  // Alternative models to try:
  // static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-pro-latest:generateContent';
  // static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent';
  // static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  static Future<String> getResponse({
    required String message,
    required String language,
  }) async {
    try {
      print("Sending request to Gemini API...");
      print("Using model: $_baseUrl");

      // Create a simple request with the correct format
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": "You are a language tutor for $language. Respond in $language. The user says: $message"
                }
              ]
            }
          ],
          "generationConfig": {
            "temperature": 0.7,
            "topK": 1,
            "topP": 1,
            "maxOutputTokens": 2048,
          }
        }),
      ).timeout(const Duration(seconds: 30));

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Extract the response text
        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null &&
            data['candidates'][0]['content']['parts'] != null &&
            data['candidates'][0]['content']['parts'].isNotEmpty) {

          return data['candidates'][0]['content']['parts'][0]['text'];
        } else {
          print("Unexpected response format: $data");
          return "I'm sorry, I couldn't understand that. Could you try rephrasing?";
        }
      } else {
        print("API Error: ${response.body}");
        throw Exception('API Error: ${response.body}');
      }
    } catch (e) {
      print("Exception: $e");
      return "Error: ${e.toString()}";
    }
  }
}