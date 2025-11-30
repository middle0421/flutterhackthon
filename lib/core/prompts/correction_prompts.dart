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
      "emoji": "😊",
      "title": "丁寧で好印象",
      "correctedMessage": "改善後のメッセージ（絵文字を含めてもOK）",
      "tips": [
        "なぜこの表現が良いかの説明1",
        "なぜこの表現が良いかの説明2"
      ],
      "replyPredictions": [
        "好印象な返信パターン1（絵文字を含めてもOK）",
        "好印象な返信パターン2",
        "好印象な返信パターン3"
      ]
    },
    {
      "emoji": "✨",
      "title": "自然な誘い方",
      "correctedMessage": "改善後のメッセージ",
      "tips": [
        "説明1",
        "説明2"
      ],
      "replyPredictions": [
        "返信パターン1",
        "返信パターン2",
        "返信パターン3"
      ]
    },
    {
      "emoji": "🥰",
      "title": "親しみやすい",
      "correctedMessage": "改善後のメッセージ",
      "tips": [
        "説明1",
        "説明2"
      ],
      "replyPredictions": [
        "返信パターン1",
        "返信パターン2",
        "返信パターン3"
      ]
    }
  ]
}''';

  /// プロンプトのガイドライン
  static const String _guidelines = '''
- 各提案は異なるトーンで（丁寧、自然、親しみやすい）
- tipsは2つずつ
- replyPredictionsは3パターンずつ（相手が好印象を持った場合の返信を想定）
- 絵文字を適度に使用して親しみやすく
- JSONのみを出力し、他の説明文は不要''';
}
