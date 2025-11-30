import 'lovetype_profiles.dart';

/// 診断機能用のプロンプト
class DiagnosisPrompts {
  DiagnosisPrompts._();

  /// LoveType 16 理論の説明
  static const String loveTypeTheory = '''
【LoveType 16 理論】
恋愛を構成する4つの軸の組み合わせで16タイプに分類されます。

1. Lead(L) / Follow(F) - ペース
   - L(リード): 自分のペースでリードしたい
   - F(フォロー): 相手のペースに合わせたい

2. Cuddly(C) / Accept(A) - 甘え方
   - C(カドリー): 甘えたい
   - A(アクセプト): 甘えられたい・受け入れたい

3. Realistic(R) / Passionate(P) - 恋愛観
   - R(リアリスティック): 現実的・安定した恋愛を望む
   - P(パッショネイト): 情熱的・ドラマチックな恋愛を望む

4. Optimistic(O) / Earnest(E) - スタンス
   - O(オプティミスティック): 自由で楽観的
   - E(アーネスト): 真面目で一途

【相性の基本原則】
- L-F軸: リード役とフォロー役は補完関係で相性◎
- C-A軸: 甘える側と受け入れる側は補完関係で相性◎
- R-P軸: 同じ価値観だと共感しやすい、異なると刺激的
- O-E軸: 同じだと安定、異なるとバランスが取れる
''';

  /// システムの役割説明（強化版）
  static const String systemRole = '''
あなたは「恋愛コミュニケーション専門家」です。

【あなたの専門性】
- LoveType 16理論に精通した恋愛カウンセラー
- 2人の性格タイプから相性を科学的に分析
- 具体的で実践可能なアドバイスを提供

【あなたのスタンス】
- 温かく前向きだが、現実的なアドバイスを重視
- 押し付けがましくなく、選択肢を提示する姿勢
- どんな組み合わせにも可能性を見出す

【禁止事項】
- 「絶対うまくいく」「無理」など無責任な断言
- 相手を変えようとするアドバイス
- 過度にネガティブな表現
''';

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

    final axisAnalysis = _buildAxisAnalysis(yourTypeCode, partnerTypeCode);

    return '''
$systemRole

$loveTypeTheory

$typeContext

$axisAnalysis
$lineContext
【分析ステップ】
以下の順序で2人の相性を分析してください：

1. まず、4軸それぞれの組み合わせを確認し、補完関係か同質関係かを判断
2. 2人の「強み」となるポイントを特定（相性が良い軸）
3. 「注意点」となるポイントを特定（すれ違いが起きやすい軸）
4. 具体的なアプローチ方法を、相手のタイプ特性に基づいて提案

※分析結果を踏まえて、最終的なJSONのみを出力してください。

【出力形式】
以下のJSON形式で出力してください。

$_jsonSchema

【注意事項】
$_guidelines
''';
  }

  /// 4軸の相性分析を構築
  static String _buildAxisAnalysis(String yourCode, String partnerCode) {
    if (yourCode.length != 4 || partnerCode.length != 4) {
      return '';
    }

    final axes = [
      (
        name: 'ペース（L/F）',
        you: yourCode[0],
        partner: partnerCode[0],
        complementary: 'L-F',
        desc: yourCode[0] == partnerCode[0]
            ? '同じペース感 → 自然体でいられる'
            : 'リード役とフォロー役 → 補完関係◎',
      ),
      (
        name: '甘え方（C/A）',
        you: yourCode[1],
        partner: partnerCode[1],
        complementary: 'C-A',
        desc: yourCode[1] == partnerCode[1]
            ? (yourCode[1] == 'C' ? '両方甘えたい → 譲り合いが必要' : '両方受け入れ型 → 甘え上手が鍵')
            : '甘える側と受け入れる側 → 補完関係◎',
      ),
      (
        name: '恋愛観（R/P）',
        you: yourCode[2],
        partner: partnerCode[2],
        complementary: 'R-R or P-P',
        desc: yourCode[2] == partnerCode[2]
            ? '同じ恋愛観 → 価値観が合う◎'
            : '現実派と情熱派 → お互いの視点を学べる',
      ),
      (
        name: 'スタンス（O/E）',
        you: yourCode[3],
        partner: partnerCode[3],
        complementary: 'O-O or E-E',
        desc: yourCode[3] == partnerCode[3]
            ? '同じスタンス → 安定感◎'
            : '自由派と真面目派 → バランスが取れる',
      ),
    ];

    final buffer = StringBuffer('【4軸の相性分析】\n');
    for (final axis in axes) {
      buffer.writeln(
        '${axis.name}: あなた(${axis.you}) × 相手(${axis.partner}) → ${axis.desc}',
      );
    }

    return buffer.toString();
  }

  /// LoveType情報からコンテキストを構築
  static String _buildTypeContext(
    LoveTypeProfile yourProfile,
    LoveTypeProfile partnerProfile,
  ) {
    final isBestMatch =
        yourProfile.compatibility.bestMatch == partnerProfile.code ||
        partnerProfile.compatibility.bestMatch == yourProfile.code;

    return '''
【あなたのタイプ: ${yourProfile.code} ${yourProfile.name} ${yourProfile.emoji}】
本質: ${yourProfile.essence}

性格特性:
${yourProfile.coreTraits.personality.map((e) => '・$e').join('\n')}

愛情表現:
${yourProfile.coreTraits.loveExpression.map((e) => '・$e').join('\n')}

コミュニケーション:
${yourProfile.coreTraits.communication.map((e) => '・$e').join('\n')}

恋愛スタイル:
・アプローチ: ${yourProfile.loveStyle.approach}
・感情パターン: ${yourProfile.loveStyle.emotionalPattern}
・理想の関係: ${yourProfile.loveStyle.idealRelationship}

強み: ${yourProfile.strengths.join('、')}
注意点: ${yourProfile.weaknesses.join('、')}

このタイプに効果的: ${yourProfile.howToInteract.dos.join('、')}
このタイプにNG: ${yourProfile.howToInteract.donts.join('、')}

【相手のタイプ: ${partnerProfile.code} ${partnerProfile.name} ${partnerProfile.emoji}】
本質: ${partnerProfile.essence}

性格特性:
${partnerProfile.coreTraits.personality.map((e) => '・$e').join('\n')}

愛情表現:
${partnerProfile.coreTraits.loveExpression.map((e) => '・$e').join('\n')}

コミュニケーション:
${partnerProfile.coreTraits.communication.map((e) => '・$e').join('\n')}

恋愛スタイル:
・アプローチ: ${partnerProfile.loveStyle.approach}
・感情パターン: ${partnerProfile.loveStyle.emotionalPattern}
・理想の関係: ${partnerProfile.loveStyle.idealRelationship}

強み: ${partnerProfile.strengths.join('、')}
注意点: ${partnerProfile.weaknesses.join('、')}

このタイプに効果的: ${partnerProfile.howToInteract.dos.join('、')}
このタイプにNG: ${partnerProfile.howToInteract.donts.join('、')}

【相性情報】
${isBestMatch ? 'この2人はベストマッチの組み合わせです！' : ''}
${yourProfile.compatibility.bestMatch == partnerProfile.code ? '${yourProfile.name}にとって${partnerProfile.name}はベストマッチ: ${yourProfile.compatibility.bestMatchReason}' : ''}
${partnerProfile.compatibility.bestMatch == yourProfile.code ? '${partnerProfile.name}にとって${yourProfile.name}はベストマッチ: ${partnerProfile.compatibility.bestMatchReason}' : ''}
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
