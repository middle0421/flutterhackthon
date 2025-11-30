import 'lovetype_profiles.dart';

/// 相性スコア計算結果
class CompatibilityScore {
  final int baseScore;
  final int lfScore;
  final int caScore;
  final int rpScore;
  final int oeScore;
  final int bestMatchBonus;
  final String lfAnalysis;
  final String caAnalysis;
  final String rpAnalysis;
  final String oeAnalysis;

  const CompatibilityScore({
    required this.baseScore,
    required this.lfScore,
    required this.caScore,
    required this.rpScore,
    required this.oeScore,
    required this.bestMatchBonus,
    required this.lfAnalysis,
    required this.caAnalysis,
    required this.rpAnalysis,
    required this.oeAnalysis,
  });

  int get totalScore =>
      baseScore + lfScore + caScore + rpScore + oeScore + bestMatchBonus;

  String get scoreBreakdown => '''
【相性スコア計算結果（タイプのみ）】
基礎点: $baseScore点
L-F軸（ペース）: ${lfScore >= 0 ? '+' : ''}$lfScore点 → $lfAnalysis
C-A軸（甘え方）: ${caScore >= 0 ? '+' : ''}$caScore点 → $caAnalysis
R-P軸（恋愛観）: ${rpScore >= 0 ? '+' : ''}$rpScore点 → $rpAnalysis
O-E軸（スタンス）: ${oeScore >= 0 ? '+' : ''}$oeScore点 → $oeAnalysis
${bestMatchBonus > 0 ? 'ベストマッチボーナス: +$bestMatchBonus点\n' : ''}━━━━━━━━━━━━━━━━━━
タイプ相性スコア: $totalScore点（最大80点）
''';
}

/// 診断機能用のプロンプト
class DiagnosisPrompts {
  DiagnosisPrompts._();

  /// 相性スコアを計算
  /// タイプだけの場合: 40〜80点
  /// LINE履歴・最近の出来事がある場合: 最大90点まで（または下がる）
  static CompatibilityScore calculateCompatibilityScore(
    String yourCode,
    String partnerCode, {
    bool isBestMatch = false,
  }) {
    if (yourCode.length != 4 || partnerCode.length != 4) {
      return const CompatibilityScore(
        baseScore: 40,
        lfScore: 0,
        caScore: 0,
        rpScore: 0,
        oeScore: 0,
        bestMatchBonus: 0,
        lfAnalysis: '判定不可',
        caAnalysis: '判定不可',
        rpAnalysis: '判定不可',
        oeAnalysis: '判定不可',
      );
    }

    // ベースライン
    const int baseline = 40;

    // L-F軸（ペース）: 補完(L×F)=+10, 同質=+5
    final yourL = yourCode[0];
    final partnerL = partnerCode[0];
    int lfScore;
    String lfAnalysis;
    if (yourL != partnerL) {
      lfScore = 10;
      lfAnalysis = 'リード役とフォロー役の補完関係◎';
    } else if (yourL == 'L') {
      lfScore = 5;
      lfAnalysis = '両方リード型 → 主導権の譲り合いが必要';
    } else {
      lfScore = 5;
      lfAnalysis = '両方フォロー型 → どちらかがリードする場面も必要';
    }

    // C-A軸（甘え方）: 補完(C×A)=+12, 同質(A×A)=+3, 同質(C×C)=-5
    final yourC = yourCode[1];
    final partnerC = partnerCode[1];
    int caScore;
    String caAnalysis;
    if (yourC != partnerC) {
      caScore = 12;
      caAnalysis = '甘える側と受け入れる側の理想的な補完関係◎◎';
    } else if (yourC == 'C') {
      caScore = -5;
      caAnalysis = '両方甘えたいタイプ → 甘え合いの譲り合いが課題';
    } else {
      caScore = 3;
      caAnalysis = '両方受け入れ型 → 甘え上手になることが鍵';
    }

    // R-P軸（恋愛観）: 同質=+8, 異質=+5
    final yourR = yourCode[2];
    final partnerR = partnerCode[2];
    int rpScore;
    String rpAnalysis;
    if (yourR == partnerR) {
      rpScore = 8;
      rpAnalysis = yourR == 'R'
          ? '同じ現実派 → 価値観が合い安定した関係◎'
          : '同じ情熱派 → ドラマチックな恋愛を共有◎';
    } else {
      rpScore = 5;
      rpAnalysis = '現実派と情熱派 → お互いの視点から学び合える';
    }

    // O-E軸（スタンス）: 同質=+5, 異質=+2
    final yourO = yourCode[3];
    final partnerO = partnerCode[3];
    int oeScore;
    String oeAnalysis;
    if (yourO == partnerO) {
      oeScore = 5;
      oeAnalysis = yourO == 'O'
          ? '同じ自由派 → 束縛なく自然体でいられる◎'
          : '同じ真面目派 → 一途で誠実な関係を築ける◎';
    } else {
      oeScore = 2;
      oeAnalysis = '自由派と真面目派 → バランスが取れた関係';
    }

    // ベストマッチボーナス
    final bestMatchBonus = isBestMatch ? 5 : 0;

    return CompatibilityScore(
      baseScore: baseline,
      lfScore: lfScore,
      caScore: caScore,
      rpScore: rpScore,
      oeScore: oeScore,
      bestMatchBonus: bestMatchBonus,
      lfAnalysis: lfAnalysis,
      caAnalysis: caAnalysis,
      rpAnalysis: rpAnalysis,
      oeAnalysis: oeAnalysis,
    );
  }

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
    String? recentContext,
  }) {
    final yourProfile = LoveTypeProfiles.getProfile(yourTypeCode);
    final partnerProfile = LoveTypeProfiles.getProfile(partnerTypeCode);

    if (yourProfile == null || partnerProfile == null) {
      return _getBasicPrompt(
        yourTypeCode,
        partnerTypeCode,
        lineHistory,
        recentContext,
      );
    }

    // ベストマッチ判定
    final isBestMatch =
        yourProfile.compatibility.bestMatch == partnerTypeCode ||
            partnerProfile.compatibility.bestMatch == yourTypeCode;

    // 相性スコアを計算（ベストマッチボーナス込み）
    final score = calculateCompatibilityScore(
      yourTypeCode,
      partnerTypeCode,
      isBestMatch: isBestMatch,
    );
    final hasLineHistory = lineHistory != null && lineHistory.isNotEmpty;
    final hasRecentContext = recentContext != null && recentContext.isNotEmpty;
    final hasAnyContext = hasLineHistory || hasRecentContext;

    final typeContext = _buildTypeContext(yourProfile, partnerProfile);

    // LINE履歴セクション
    final lineSection = hasLineHistory
        ? '''
【LINE履歴】
$lineHistory

LINE履歴から読み取れること：
- 会話の頻度と返信スピード → 相性の良さを示す
- 絵文字やスタンプの使用 → 親密度を示す
- 話題の広がりや深さ → 相性の深さを示す
- ネガティブなやり取りの有無 → 課題を示す
'''
        : '';

    // 最近の出来事・アピールセクション
    final recentSection = hasRecentContext
        ? '''
【最近の出来事・状況】
$recentContext

この情報から読み取れること：
- 2人の関係性の現状
- 相手への気持ちや熱量
- アプローチの機会やタイミング
- 具体的なアドバイスに活かせるポイント
'''
        : '';

    // スコア調整の説明（LINE履歴・最近の出来事がメイン）
    final scoreAdjustment = hasAnyContext
        ? '''
【重要：スコア調整について】
タイプ相性スコア（${score.totalScore}点）を基準に、以下の実際のやり取りに基づいて大きく調整してください：
${hasLineHistory ? '- LINE履歴の内容: ±15点（最重要！実際の会話から相性を判断）' : ''}
${hasRecentContext ? '- 最近の出来事・状況: ±10点（リアルな関係性を反映）' : ''}

※LINE履歴や最近の出来事の内容が良ければ大幅にプラス、悪ければ大幅にマイナスしてください
※最終スコアは必ず90点以下にしてください（完璧な相性は存在しません）
※最終スコアは40点未満にはしないでください
'''
        : '';

    return '''
$systemRole

$loveTypeTheory

$typeContext

${score.scoreBreakdown}
$lineSection
$recentSection
$scoreAdjustment
【重要：スコアについて】
基礎スコアは ${score.totalScore}点 です。
${hasAnyContext ? '追加情報を考慮して調整し、最終スコアをcompatibilityScoreに設定してください。' : 'このスコアをそのままcompatibilityScoreに設定してください。'}

【分析ステップ】
以下の順序で2人の相性を分析してください：

1. 4軸それぞれの計算結果を確認し、強みと課題を特定
2. 2人の「強み」となるポイントを3つ挙げる（相性が良い軸を中心に）
3. 相手のタイプ特性に基づいた具体的なアプローチ方法を3つ提案
${hasLineHistory ? '4. LINE履歴の会話パターンを踏まえたアドバイスを含める' : ''}
${hasRecentContext ? '${hasLineHistory ? '5' : '4'}. 最近の出来事・状況を踏まえた具体的なアドバイスを含める' : ''}

※分析結果を踏まえて、最終的なJSONのみを出力してください。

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
    String? recentContext,
  ) {
    final score = calculateCompatibilityScore(yourTypeCode, partnerTypeCode);

    return '''
$systemRole

【あなたのタイプ】$yourTypeCode
【相手のタイプ】$partnerTypeCode

${score.scoreBreakdown}

${lineHistory != null && lineHistory.isNotEmpty ? '【LINE履歴】\n$lineHistory\n' : ''}
${recentContext != null && recentContext.isNotEmpty ? '【最近の出来事・状況】\n$recentContext\n' : ''}

上記の情報を元に、2人の相性を診断してください。
基礎スコアは ${score.totalScore}点 です。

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
【スコア決定の優先順位】
1. LINE履歴がある場合: 実際のやり取りを最重要視し、±15点で大きく調整
2. 最近の出来事がある場合: リアルな関係性を反映し、±10点で調整
3. タイプ相性のみの場合: 計算されたスコアをそのまま使用（40〜80点）

【スコアの範囲】
- 最大: 90点（完璧な相性は存在しない）
- 最小: 40点
- タイプのみ: 40〜80点
- LINE履歴・最近の出来事あり: 40〜90点

【その他】
- compatibilityTitleは不要（内部ロジックで自動決定されます）
- compatibilityPointsは3つ、4軸の分析結果に基づいた具体的なポイント
- approachesは3つ、相手のタイプの「効果的なアプローチ」と「NGなアプローチ」を考慮した提案
- summaryは2人の相性を一言でまとめる（50文字以内）
- LINE履歴がある場合は、会話パターンも考慮してより具体的なアドバイスを
- JSONのみを出力し、他の説明文は不要''';
}
