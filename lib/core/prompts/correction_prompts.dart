import 'lovetype_profiles.dart';

/// 添削機能用のプロンプト
class CorrectionPrompts {
  CorrectionPrompts._();

  /// システムの役割説明
  static const String systemRole =
      'あなたは恋愛メッセージの添削AIです。相手のタイプに合わせた効果的なメッセージを提案します。';

  /// 添削リクエストのプロンプトを生成（LoveType情報付き）
  static String getCorrectionPrompt(
    String originalMessage, {
    String? yourTypeCode,
    String? partnerTypeCode,
    String? recentContext,
  }) {
    final typeContext = _buildTypeContext(yourTypeCode, partnerTypeCode);
    final contextSection = recentContext != null && recentContext.isNotEmpty
        ? '''
【最近の出来事・状況】
$recentContext
上記の状況を考慮して、適切なメッセージを提案してください。
'''
        : '';

    return '''
$systemRole
$typeContext
$contextSection
以下のメッセージを3パターンで改善してください。

【元のメッセージ】
$originalMessage

【出力形式】
以下のJSON形式で出力してください。必ず3つの提案を含めてください。

$_jsonSchema

【注意事項】
$_guidelines
''';
  }

  /// LoveType情報からコンテキストを構築
  static String _buildTypeContext(
    String? yourTypeCode,
    String? partnerTypeCode,
  ) {
    if (yourTypeCode == null || partnerTypeCode == null) {
      return '';
    }

    final yourProfile = LoveTypeProfiles.getProfile(yourTypeCode);
    final partnerProfile = LoveTypeProfiles.getProfile(partnerTypeCode);

    if (yourProfile == null || partnerProfile == null) {
      return '';
    }

    return '''
${yourProfile.toCorrectionPrompt(partnerProfile: partnerProfile)}
上記のタイプ特性を考慮して、相手に響くメッセージに改善してください。
''';
  }

  /// JSON出力スキーマ
  static const String _jsonSchema = '''
{
  "suggestions": [
    {
      "emoji": "💬",
      "title": "ストレート",
      "correctedMessage": "改善後のメッセージ（絵文字を含めてもOK）",
      "tips": [
        "なぜこの表現が良いかの説明1",
        "なぜこの表現が良いかの説明2"
      ],
      "replyPredictions": {
        "good": "🔥 好感触な返信（乗り気・ポジティブ）",
        "neutral": "😊 普通の返信（無難・様子見）",
        "bad": "😅 微妙な返信（引いてる・スルー気味）"
      }
    },
    {
      "emoji": "😊",
      "title": "自然＋親しみ",
      "correctedMessage": "改善後のメッセージ",
      "tips": [
        "説明1",
        "説明2"
      ],
      "replyPredictions": {
        "good": "🔥 好感触な返信",
        "neutral": "😊 普通の返信",
        "bad": "😅 微妙な返信"
      }
    },
    {
      "emoji": "❓",
      "title": "質問返し",
      "correctedMessage": "改善後のメッセージ",
      "tips": [
        "説明1",
        "説明2"
      ],
      "replyPredictions": {
        "good": "🔥 好感触な返信",
        "neutral": "😊 普通の返信",
        "bad": "😅 微妙な返信"
      }
    }
  ]
}''';

  /// プロンプトのガイドライン
  static const String _guidelines = '''
- 【重要】元メッセージの口調（丁寧語/タメ口）を分析し、同じトーンを維持すること
- パターン1「ストレート」: 回りくどくない直球表現。伝えたいことをハッキリ
- パターン2「自然＋親しみ」: カジュアルで親しみやすい表現
- パターン3「質問返し」: 相手に興味を示し、会話を続けやすい形
- tipsは2つずつ
- replyPredictionsは温度感別に3つ（good/neutral/bad）
  - good: 乗り気・ポジティブな返信
  - neutral: 無難・様子見な返信
  - bad: ちょっと引いてる・スルー気味な返信
- 絵文字を適度に使用して親しみやすく
- JSONのみを出力し、他の説明文は不要''';
}
