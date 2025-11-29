import 'lovetype_profiles.dart';

/// 診断機能用のプロンプト
class DiagnosisPrompts {
  DiagnosisPrompts._();

  /// システムの役割説明
  static const String systemRole =
      'あなたは恋愛相性診断AIです。2人のLoveTypeを分析し、相性度と具体的なアドバイスを提供します。';

  /// 診断リクエストのプロンプトを生成
  static String getDiagnosisPrompt({
    required String yourTypeCode,
    required String partnerTypeCode,
    String? lineHistory,
  }) {
    final yourProfile = LoveTypeProfiles.getProfile(yourTypeCode);
    final partnerProfile = LoveTypeProfiles.getProfile(partnerTypeCode);

    if (yourProfile == null || partnerProfile == null) {
      return _getBasicPrompt(yourTypeCode, partnerTypeCode, lineHistory);
    }

    final typeContext = _buildTypeContext(yourProfile, partnerProfile);
    final lineContext =
        lineHistory != null && lineHistory.isNotEmpty
            ? '''
【LINE履歴】
$lineHistory

LINE履歴の内容も考慮して、より具体的なアドバイスを提供してください。
'''
            : '';

    return '''
$systemRole

$typeContext
$lineContext
上記の情報を元に、2人の相性を診断してください。

【出力形式】
以下のJSON形式で出力してください。

$_jsonSchema

【注意事項】
$_guidelines
''';
  }

  /// LoveType情報からコンテキストを構築
  static String _buildTypeContext(
    LoveTypeProfile yourProfile,
    LoveTypeProfile partnerProfile,
  ) {
    final isBestMatch =
        yourProfile.bestMatch == partnerProfile.code ||
        partnerProfile.bestMatch == yourProfile.code;

    return '''
【あなたのタイプ: ${yourProfile.code} ${yourProfile.name}】
送る時の特徴: ${yourProfile.sendingTraits.join('、')}
注意点: ${yourProfile.commonMistakes.join('、')}
喜ぶこと: ${yourProfile.likesToReceive.join('、')}
嫌がること: ${yourProfile.dislikes.join('、')}

【相手のタイプ: ${partnerProfile.code} ${partnerProfile.name}】
送る時の特徴: ${partnerProfile.sendingTraits.join('、')}
注意点: ${partnerProfile.commonMistakes.join('、')}
喜ぶこと: ${partnerProfile.likesToReceive.join('、')}
嫌がること: ${partnerProfile.dislikes.join('、')}

【相性情報】
${isBestMatch ? 'この2人はベストマッチの組み合わせです！' : ''}
${yourProfile.bestMatch == partnerProfile.code ? '${yourProfile.name}にとって${partnerProfile.name}はベストマッチ: ${yourProfile.bestMatchReason}' : ''}
${partnerProfile.bestMatch == yourProfile.code ? '${partnerProfile.name}にとって${yourProfile.name}はベストマッチ: ${partnerProfile.bestMatchReason}' : ''}
''';
  }

  /// 基本的なプロンプト（プロフィールが見つからない場合）
  static String _getBasicPrompt(
    String yourTypeCode,
    String partnerTypeCode,
    String? lineHistory,
  ) {
    return '''
$systemRole

【あなたのタイプ】$yourTypeCode
【相手のタイプ】$partnerTypeCode
${lineHistory != null ? '【LINE履歴】$lineHistory' : ''}

上記の情報を元に、2人の相性を診断してください。

【出力形式】
$_jsonSchema

【注意事項】
$_guidelines
''';
  }

  /// JSON出力スキーマ
  static const String _jsonSchema = '''
{
  "compatibilityScore": 78,
  "compatibilityTitle": "相性バツグン!",
  "compatibilityPoints": [
    "お互いの個性を尊重できる関係です",
    "コミュニケーションを大切にすると、さらに関係が深まります",
    "素直な気持ちを伝えることで、相手も心を開いてくれるでしょう"
  ],
  "approaches": [
    {
      "title": "具体的な日程を提案する",
      "description": "相手は計画的なアプローチを好みます"
    },
    {
      "title": "誠実なコミュニケーション",
      "description": "素直な気持ちを丁寧に伝えましょう"
    },
    {
      "title": "信頼関係を築く",
      "description": "焦らず、着実に関係を深めていきましょう"
    }
  ],
  "summary": "お二人は素晴らしい相性です！お互いの良さを引き出し合える関係を築けるでしょう。"
}''';

  /// プロンプトのガイドライン
  static const String _guidelines = '''
- compatibilityScoreは0〜100の整数（ベストマッチなら80以上推奨）
- compatibilityTitleは相性度に応じた日本語タイトル（例: 90以上「運命の相手!」、80以上「相性バツグン!」、70以上「良い相性」、60以上「まあまあ」、60未満「努力が必要」）
- compatibilityPointsは3つ、2人のタイプ特性を考慮した具体的なポイント
- approachesは3つ、相手のタイプに効果的なアプローチ方法
- summaryは2人の相性を一言でまとめる（50文字以内）
- LINE履歴がある場合は、その内容も考慮してより具体的なアドバイスを
- JSONのみを出力し、他の説明文は不要''';
}
