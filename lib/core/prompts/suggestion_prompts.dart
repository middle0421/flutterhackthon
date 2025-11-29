/// 返信提案機能用のプロンプト
class SuggestionPrompts {
  SuggestionPrompts._();

  /// システムの役割説明
  static const String systemRole = 'あなたは恋愛メッセージの返信提案AIです。';

  /// 返信提案リクエストのプロンプトを生成
  static String getSuggestionPrompt(String receivedMessage) => '''
$systemRole
相手から届いた以下のメッセージに対する返信案を3パターン提案してください。

【相手からのメッセージ】
$receivedMessage

【出力形式】
以下のJSON形式で出力してください。必ず3つの提案を含めてください。

$_jsonSchema

【注意事項】
$_guidelines
''';

  /// JSON出力スキーマ
  static const String _jsonSchema = '''
{
  "suggestions": [
    {
      "emoji": "💕",
      "title": "積極的な返信",
      "suggestedMessage": "提案する返信メッセージ（絵文字を含めてもOK）",
      "tips": [
        "この返信が効果的な理由1",
        "この返信が効果的な理由2"
      ],
      "expectedReactions": [
        "相手の予想されるリアクション1",
        "相手の予想されるリアクション2",
        "相手の予想されるリアクション3"
      ]
    },
    {
      "emoji": "😊",
      "title": "自然体な返信",
      "suggestedMessage": "提案する返信メッセージ",
      "tips": [
        "理由1",
        "理由2"
      ],
      "expectedReactions": [
        "リアクション1",
        "リアクション2",
        "リアクション3"
      ]
    },
    {
      "emoji": "🥰",
      "title": "可愛らしい返信",
      "suggestedMessage": "提案する返信メッセージ",
      "tips": [
        "理由1",
        "理由2"
      ],
      "expectedReactions": [
        "リアクション1",
        "リアクション2",
        "リアクション3"
      ]
    }
  ]
}''';

  /// プロンプトのガイドライン
  static const String _guidelines = '''
- 各提案は異なるトーンで（積極的、自然体、可愛らしい）
- tipsは2つずつ（なぜこの返信が良いかを説明）
- expectedReactionsは3パターンずつ（相手がどう反応するか予想）
- 絵文字を適度に使用して親しみやすく
- 相手との距離感を縮める返信を心がける
- JSONのみを出力し、他の説明文は不要''';
}
