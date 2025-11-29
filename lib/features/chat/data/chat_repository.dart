import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ChatRepository {
  GenerativeModel? _model;
  ChatSession? _chat;

  Future<void> initialize() async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'your_api_key_here') {
      throw Exception('GEMINI_API_KEY not found in .env file');
    }

    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKey,
    );
    _chat = _model!.startChat();
  }

  Future<String> sendMessage(String message) async {
    if (_chat == null) {
      await initialize();
    }

    try {
      final response = await _chat!.sendMessage(Content.text(message));
      return response.text ?? 'No response';
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  void resetChat() {
    if (_model != null) {
      _chat = _model!.startChat();
    }
  }
}
