import 'lovetype_profiles.dart';

/// 返信提言機能用のプロンプト
class SuggestionPrompts {
  SuggestionPrompts._();

  /// システムの役割説明
  static const String systemRole =
      'あなたは恋愛メッセージの返信提言AIです。相手のタイプを理解し、あなたらしさを活かした返信を提案します。';

  /// 返信提言リクエストのプロンプトを生成（LoveType情報付き）
  static String getSuggestionPrompt(
    String receivedMessage, {
    String? yourTypeCode,
    String? partnerTypeCode,
    String? recentContext,
  }) {
    final typeContext = _buildTypeContext(yourTypeCode, partnerTypeCode);
    final contextSection =
        recentContext != null && recentContext.isNotEmpty
            ? '''
【最近の出来事・状況】
$recentContext
上記の状況を考慮して、適切な返信を提案してください。
'''
            : '';

    return '''
$systemRole
$typeContext
$contextSection
相手から届いた以下のメッセージに対する返信案を3パターン提案してください。

【相手からのメッセージ】
$receivedMessage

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
${yourProfile.toSuggestionPrompt(partnerProfile: partnerProfile)}
上記のタイプ特性を考慮して、相手の意図を理解し、あなたらしい返信を提案してください。
''';
  }

  /// JSON出力スキーマ
  static const String _jsonSchema = '''
{
  "suggestions": [
    {
      "emoji": "😊",
      "title": "自然体",
      "suggestedMessage": "提案する返信メッセージ（絵文字を含めてもOK）",
      "tips": [
        "この返信が効果的な理由1",
        "この返信が効果的な理由2"
      ],
      "expectedReactions": {
        "good": "🔥 好感触な反応（乗り気・ポジティブ）",
        "neutral": "😊 普通の反応（無難・様子見）",
        "bad": "😅 微妙な反応（引いてる・スルー気味）"
      }
    },
    {
      "emoji": "❓",
      "title": "質問返し",
      "suggestedMessage": "提案する返信メッセージ",
      "tips": [
        "理由1",
        "理由2"
      ],
      "expectedReactions": {
        "good": "🔥 好感触な反応",
        "neutral": "😊 普通の反応",
        "bad": "😅 微妙な反応"
      }
    },
    {
      "emoji": "👀",
      "title": "様子見",
      "suggestedMessage": "提案する返信メッセージ",
      "tips": [
        "理由1",
        "理由2"
      ],
      "expectedReactions": {
        "good": "🔥 好感触な反応",
        "neutral": "😊 普通の反応",
        "bad": "😅 微妙な反応"
      }
    }
  ]
}''';

  /// プロンプトのガイドライン
  static const String _guidelines = '''
- 【最重要】センシティブな話題への配慮
  - 恋愛の失敗（別れ、振られた、片思い終了など）
  - 孤独感（彼氏/彼女いない、友達少ないなど）
  - 仕事・学業の失敗（クビ、不合格、失敗など）
  - 健康・体調の問題
  - 家族・人間関係のトラブル
  → これらの話題には「なんで？」「どうして？」など原因を追求する質問は絶対にNG
  → 代わりに「共感」「寄り添い」「受け止め」を優先すること
  → 例: 「そうなんだ、話してくれてありがとう」「大変だったね」など
- 【重要】「余裕」を感じさせる返信を心がける
  - 執着・必死さ・焦りを感じさせる表現は避ける
  - NG例: 「絶対返事ちょうだいね！」「既読ついたのに…」「お願いだから」
  - OK例: 軽やかで、相手にプレッシャーを与えない表現
  - 「この人は私がいなくても大丈夫」と思わせる余裕感が魅力につながる
- 【重要】質問攻めを避ける
  - 一方的に質問を連発すると「尋問」のようになり、相手は疲れる
  - 1つのメッセージに質問は1つまで
  - NG例: 「何してた？」「どこ行ったの？」「誰と？」と連続で聞く
  - 質問よりも「共感」「リアクション」「感想」を優先する
  - 相手の話を受け止めてから、自然な流れで1つだけ質問する
  - 質問の流れで、会話のキャッチボールを自然にする
- 【重要】相手のメッセージの口調（丁寧語/タメ口）を分析し、同じトーンで返信を提案すること
- 【重要】全てのパターンで親しみやすさを意識すること
- パターン1「自然体」: 力まず自然な返信
- パターン2「質問返し」: 相手に興味を示し、会話を広げる返信
  ※ただしセンシティブな話題では「深掘り」ではなく「気持ちに寄り添う質問」に変更
  例: 「話聞くよ？」「大丈夫？無理しないでね」など
  ※質問は1つまで。尋問にならないようにする
- パターン3「様子見」: 控えめに相手の反応を見る返信
- tipsは2つずつ（なぜこの返信が良いかを説明）
- expectedReactionsは温度感別に3つ（good/neutral/bad）
  - good: 乗り気・ポジティブな反応
  - neutral: 無難・様子見な反応
  - bad: ちょっと引いてる・スルー気味な反応
- 絵文字を適度に使用して親しみやすく
- JSONのみを出力し、他の説明文は不要''';
}
