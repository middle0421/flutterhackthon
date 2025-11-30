import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../core/prompts/diagnosis_prompts.dart';
import '../domain/models/diagnosis_result.dart';

class DiagnosisRepository {
  GenerativeModel? _model;

  Future<void> _ensureInitialized() async {
    if (_model != null) return;

    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'your_api_key_here') {
      throw Exception('GEMINI_API_KEY not found in .env file');
    }

    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKey,
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );
  }

  Future<DiagnosisResult> getDiagnosis({
    required String yourTypeCode,
    required String partnerTypeCode,
    String? lineHistory,
    String? recentContext,
  }) async {
    await _ensureInitialized();

    final prompt = DiagnosisPrompts.getDiagnosisPrompt(
      yourTypeCode: yourTypeCode,
      partnerTypeCode: partnerTypeCode,
      lineHistory: lineHistory,
      recentContext: recentContext,
    );

    try {
      final response = await _model!.generateContent([Content.text(prompt)]);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception('Empty response from AI');
      }

      final jsonData = jsonDecode(responseText) as Map<String, dynamic>;
      return DiagnosisResult.fromJson(jsonData);
    } catch (e) {
      throw Exception('診断の生成に失敗しました: $e');
    }
  }
}
