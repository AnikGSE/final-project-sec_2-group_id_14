import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../services/gemini_service.dart';

class ChatProvider extends ChangeNotifier {
  final List<Message> _messages = [];
  bool _isLoading = false;
  String? _selectedLanguage;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get selectedLanguage => _selectedLanguage;

  void setLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  void addMessage(String text, bool isUser) {
    _messages.add(Message(text: text, isUser: isUser));
    notifyListeners();
  }

  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty || _selectedLanguage == null) return;

    print("User message: $message");
    addMessage(message, true);
    _isLoading = true;
    notifyListeners();

    try {
      final response = await GeminiService.getResponse(
        message: message,
        language: _selectedLanguage!,
      );
      print("Gemini response: $response");
      addMessage(response, false);
    } catch (e) {
      print("Error: $e");
      addMessage("Sorry, I'm having trouble responding right now. Please try again.", false);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages.clear();
    notifyListeners();
  }
}