import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  static GeminiService? _instance;
  late GenerativeModel _model;
  late ChatSession _chat;

  GeminiService._();

  static Future<GeminiService> getInstance() async {
    if (_instance == null) {
      _instance = GeminiService._();
      await _instance!._initialize();
    }
    return _instance!;
  }

  Future<void> _initialize() async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'your_api_key_here') {
      throw Exception('GEMINI_API_KEY not found in .env file');
    }

    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKey,
    );
    _chat = _model.startChat();
  }

  Future<String> sendMessage(String message) async {
    try {
      final response = await _chat.sendMessage(Content.text(message));
      return response.text ?? 'No response';
    } catch (e) {
      return 'Error: $e';
    }
  }

  void resetChat() {
    _chat = _model.startChat();
  }
}
