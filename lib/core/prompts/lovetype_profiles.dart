/// LoveType別のプロンプト用プロフィール
class LoveTypeProfiles {
  LoveTypeProfiles._();

  /// タイプコードからプロフィールを取得
  static LoveTypeProfile? getProfile(String code) {
    return profiles[code];
  }

  /// 全プロフィール
  static const Map<String, LoveTypeProfile> profiles = {
    'FCRO': LoveTypeProfile(
      code: 'FCRO',
      name: 'ロマンスマジシャン',
      sendingTraits: [
        '情熱的でロマンチックな表現を好む',
        'サプライズや独創的なアプローチが得意',
        'ユーモアを交えた魅力的な話術',
      ],
      commonMistakes: ['感情の起伏が激しく一貫性に欠けることがある', '理想主義的になりすぎて現実とギャップが生じる'],
      likesToReceive: ['自由さを尊重してくれるメッセージ', '変化や新鮮さを楽しむ姿勢', 'オープンで率直なコミュニケーション'],
      dislikes: ['束縛や制限を感じる表現', '退屈で型にはまったメッセージ'],
      bestMatch: 'LAPE',
      bestMatchReason: '包容力と安定感が情熱を受け止めてくれる',
    ),
    'FCRE': LoveTypeProfile(
      code: 'FCRE',
      name: 'ちゃっかりうさぎ',
      sendingTraits: ['愛らしく計算された表現が得意', '相手の反応を見ながら調整する', '甘え上手でかわいらしい言葉選び'],
      commonMistakes: ['計算しすぎて不自然になることがある', '本音が見えにくくなりがち'],
      likesToReceive: ['褒められる・認められるメッセージ', '安心感を与えてくれる言葉', 'さりげない気遣い'],
      dislikes: ['見透かされるような直接的な指摘', '冷たく事務的な対応'],
      bestMatch: 'LAPE',
      bestMatchReason: '包容力があり安心して甘えられる',
    ),
    'FCPO': LoveTypeProfile(
      code: 'FCPO',
      name: '恋愛モンスター',
      sendingTraits: ['エネルギッシュで積極的なアプローチ', 'ストレートな愛情表現', '熱量の高いメッセージ'],
      commonMistakes: ['押しが強すぎて相手を引かせることがある', '自分のペースで進めすぎる'],
      likesToReceive: ['同じ熱量で返してくれる反応', '情熱を受け止めてくれる姿勢', 'はっきりとした好意の表現'],
      dislikes: ['曖昧な返事や態度', 'テンションの低い反応'],
      bestMatch: 'LARE',
      bestMatchReason: 'バランス感覚で情熱を上手に受け止める',
    ),
    'FCPE': LoveTypeProfile(
      code: 'FCPE',
      name: '忠犬ハチ公',
      sendingTraits: ['一途で誠実なメッセージ', '相手を第一に考えた言葉選び', '安定感のある愛情表現'],
      commonMistakes: ['尽くしすぎて重く感じられることがある', '自分の気持ちを後回しにしがち'],
      likesToReceive: ['感謝や労いの言葉', '信頼を示すメッセージ', '安心できる誠実な対応'],
      dislikes: ['軽い扱いや不誠実な態度', '気持ちを無視されること'],
      bestMatch: 'LAPO',
      bestMatchReason: '柔軟に受け止めてくれる適応力がある',
    ),
    'FARO': LoveTypeProfile(
      code: 'FARO',
      name: '不思議生命体',
      sendingTraits: ['ミステリアスで独特な表現', '予測不能なメッセージ展開', '深い思考を感じさせる言葉'],
      commonMistakes: ['意図が伝わりにくいことがある', '相手を困惑させることがある'],
      likesToReceive: ['個性を理解しようとする姿勢', '深い話題への興味', '自分のペースを尊重してくれること'],
      dislikes: ['表面的な会話', '無理に理解しようと詮索されること'],
      bestMatch: 'LCRO',
      bestMatchReason: '独立性を尊重し合える関係',
    ),
    'FARE': LoveTypeProfile(
      code: 'FARE',
      name: '敏腕マネージャー',
      sendingTraits: ['サポート力の高いメッセージ', '相手の成長を促す言葉選び', '計画的で思慮深い表現'],
      commonMistakes: ['アドバイスが多すぎると説教臭くなる', '相手を管理しすぎる傾向'],
      likesToReceive: ['感謝や頼りにされている実感', '成果や努力を認める言葉', '論理的で建設的な会話'],
      dislikes: ['感情的で非論理的な対応', '努力を軽視されること'],
      bestMatch: 'LCPE',
      bestMatchReason: '素直に頼ってくれる関係が築ける',
    ),
    'FAPO': LoveTypeProfile(
      code: 'FAPO',
      name: 'デビル天使',
      sendingTraits: ['天使と悪魔の両面を持つ表現', '駆け引きが上手なメッセージ', '魅力的なギャップを演出'],
      commonMistakes: ['駆け引きが過ぎると信頼を失う', '本心が見えにくくなる'],
      likesToReceive: ['自分の魅力を認めてくれる言葉', '刺激的で飽きない会話', '駆け引きを楽しんでくれる相手'],
      dislikes: ['退屈な定型文', '見透かしたような態度'],
      bestMatch: 'LARO',
      bestMatchReason: '安定感がありつつ刺激も理解してくれる',
    ),
    'FAPE': LoveTypeProfile(
      code: 'FAPE',
      name: '最後の恋人',
      sendingTraits: ['運命を感じさせるロマンチックな表現', '深い絆を求めるメッセージ', '真剣で誠実な愛情表現'],
      commonMistakes: ['重くなりすぎることがある', '理想を求めすぎて相手にプレッシャー'],
      likesToReceive: ['特別な存在だと感じられる言葉', '長期的な関係を示唆するメッセージ', '深い愛情表現'],
      dislikes: ['軽い関係を示唆する言葉', '曖昧な態度'],
      bestMatch: 'LAPE',
      bestMatchReason: '誠実さと責任感で深い絆を築ける',
    ),
    'LAPE': LoveTypeProfile(
      code: 'LAPE',
      name: 'キャプテンライオン',
      sendingTraits: ['リーダーシップを感じる頼もしい表現', '包容力のある優しいメッセージ', '責任感と誠実さが伝わる言葉'],
      commonMistakes: ['頼りがいを見せすぎて堅くなる', '相手の自主性を奪いがち'],
      likesToReceive: ['尊敬や信頼を示す言葉', '素直に頼ってくれるメッセージ', '感謝の気持ち'],
      dislikes: ['リーダーシップを否定されること', '信頼を裏切る行為'],
      bestMatch: 'FCRO',
      bestMatchReason: '情熱と創造性を受け止め支えられる',
    ),
    'LARO': LoveTypeProfile(
      code: 'LARO',
      name: '憧れの先輩',
      sendingTraits: ['尊敬を集める頼れる表現', '的確なアドバイスを含むメッセージ', '落ち着いた大人の言葉選び'],
      commonMistakes: ['上から目線に感じられることがある', '距離感が遠くなりがち'],
      likesToReceive: ['尊敬や憧れを示す言葉', '頼りにされている実感', '成長を認めてくれるメッセージ'],
      dislikes: ['馴れ馴れしすぎる態度', '軽く扱われること'],
      bestMatch: 'FAPO',
      bestMatchReason: '刺激を与えつつ安定した関係を築ける',
    ),
    'LARE': LoveTypeProfile(
      code: 'LARE',
      name: 'カリスマバランサー',
      sendingTraits: ['バランスの取れた絶妙な表現', '空気を読んだ適切なメッセージ', '調和を大切にする言葉選び'],
      commonMistakes: ['八方美人に見えることがある', '自分の意見が見えにくくなる'],
      likesToReceive: ['バランス感覚を認めてくれる言葉', '調和を大切にする姿勢', '穏やかで安定した対応'],
      dislikes: ['極端な態度や表現', '調和を乱す行為'],
      bestMatch: 'FCPO',
      bestMatchReason: '情熱を上手にバランスして受け止められる',
    ),
    'LAPO': LoveTypeProfile(
      code: 'LAPO',
      name: 'パーフェクトカメレオン',
      sendingTraits: ['相手に合わせた柔軟な表現', '状況適応力の高いメッセージ', '自然体で心地よい言葉選び'],
      commonMistakes: ['自分らしさが見えにくくなる', '合わせすぎて疲れることがある'],
      likesToReceive: ['自然体を受け入れてくれる言葉', '変化を楽しんでくれる姿勢', 'ありのままを認めるメッセージ'],
      dislikes: ['固定観念を押し付けられること', '変化を否定されること'],
      bestMatch: 'FCPE',
      bestMatchReason: '一途な愛情を柔軟に受け止められる',
    ),
    'LCRO': LoveTypeProfile(
      code: 'LCRO',
      name: 'ボス猫',
      sendingTraits: ['独立性の高いクールな表現', 'マイペースなメッセージ展開', 'プライドを感じさせる言葉選び'],
      commonMistakes: ['クールすぎて冷たく感じられる', '相手を寄せ付けない雰囲気'],
      likesToReceive: ['独立性を尊重してくれる言葉', '適度な距離感のメッセージ', 'プライドを傷つけない対応'],
      dislikes: ['しつこいアプローチ', '依存的な態度'],
      bestMatch: 'FARO',
      bestMatchReason: 'お互いの独立性を尊重し合える',
    ),
    'LCRE': LoveTypeProfile(
      code: 'LCRE',
      name: '隠れベイビー',
      sendingTraits: [
        '控えめだが可愛らしさを秘めた表現',
        '内に秘めた甘えを感じさせるメッセージ',
        'シャイだけど愛情深い言葉選び',
      ],
      commonMistakes: ['気持ちが伝わりにくいことがある', '素直になれず誤解を生むことも'],
      likesToReceive: ['安心感を与えてくれる言葉', '急かさずゆっくり待ってくれる姿勢', '本音を引き出してくれるメッセージ'],
      dislikes: ['急かされること', '強引なアプローチ'],
      bestMatch: 'LAPE',
      bestMatchReason: '包容力で安心して素直になれる',
    ),
    'LCPO': LoveTypeProfile(
      code: 'LCPO',
      name: '主役体質',
      sendingTraits: ['華やかで注目を集める表現', '自信に満ちたメッセージ', 'エンターテイナー的な言葉選び'],
      commonMistakes: ['自己中心的に見えることがある', '相手の話を聞かないことも'],
      likesToReceive: ['褒め言葉や称賛', '注目してくれている実感', '盛り上げてくれる反応'],
      dislikes: ['無視や関心のない態度', '批判や否定'],
      bestMatch: 'FARE',
      bestMatchReason: 'サポートしながら輝かせてくれる',
    ),
    'LCPE': LoveTypeProfile(
      code: 'LCPE',
      name: '感情豊かベイビー',
      sendingTraits: ['感情がストレートに伝わる表現', '豊かな感情表現のメッセージ', '素直で純粋な言葉選び'],
      commonMistakes: ['感情的になりすぎることがある', '気分の波が激しく見える'],
      likesToReceive: ['感情を受け止めてくれる言葉', '共感を示すメッセージ', '優しく包み込んでくれる対応'],
      dislikes: ['感情を否定されること', '冷たく突き放す態度'],
      bestMatch: 'FARE',
      bestMatchReason: '感情を理解しサポートしてくれる',
    ),
  };
}

/// LoveTypeのプロンプト用プロフィール
class LoveTypeProfile {
  final String code;
  final String name;
  final List<String> sendingTraits;
  final List<String> commonMistakes;
  final List<String> likesToReceive;
  final List<String> dislikes;
  final String bestMatch;
  final String bestMatchReason;

  const LoveTypeProfile({
    required this.code,
    required this.name,
    required this.sendingTraits,
    required this.commonMistakes,
    required this.likesToReceive,
    required this.dislikes,
    required this.bestMatch,
    required this.bestMatchReason,
  });

  /// 添削用のプロンプト文を生成
  String toCorrectionPrompt({required LoveTypeProfile partnerProfile}) {
    return '''
【あなたのタイプ: $code $name】
送る時の特徴: ${sendingTraits.join('、')}
注意点: ${commonMistakes.join('、')}

【相手のタイプ: ${partnerProfile.code} ${partnerProfile.name}】
喜ぶこと: ${partnerProfile.likesToReceive.join('、')}
嫌がること: ${partnerProfile.dislikes.join('、')}
''';
  }

  /// 提言用のプロンプト文を生成
  String toSuggestionPrompt({required LoveTypeProfile partnerProfile}) {
    return '''
【相手のタイプ: ${partnerProfile.code} ${partnerProfile.name}】
送る時の特徴: ${partnerProfile.sendingTraits.join('、')}
（相手のメッセージの意図を理解する参考に）

【あなたのタイプ: $code $name】
あなたらしい表現: ${sendingTraits.join('、')}
喜ぶこと: ${likesToReceive.join('、')}

【相性】
${bestMatch == partnerProfile.code ? 'ベストマッチ！ $bestMatchReason' : ''}
''';
  }
}
