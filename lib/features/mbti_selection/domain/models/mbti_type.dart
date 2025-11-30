import 'package:flutter/material.dart';

class LoveType {
  final String code;
  final String name;
  final String description;
  final IconData icon;
  final String emoji;

  const LoveType({
    required this.code,
    required this.name,
    required this.description,
    required this.icon,
    required this.emoji,
  });

  /// コードから LoveType を取得
  static LoveType fromCode(String code) {
    return loveTypes.firstWhere(
      (type) => type.code == code,
      orElse: () => loveTypes.first,
    );
  }
}

const loveTypes = [
  // Row 1 - F系統
  LoveType(
    code: 'FCRO',
    name: 'ロマンスマジシャン',
    description: '情熱と魅力で恋愛を彩る天才的な性格タイプ',
    icon: Icons.auto_fix_high,
    emoji: '🎩',
  ),
  LoveType(
    code: 'FCRE',
    name: 'ちゃっかりうさぎ',
    description: '愛らしさと計算高さを併せ持つタイプ',
    icon: Icons.cruelty_free,
    emoji: '🐰',
  ),
  LoveType(
    code: 'FCPO',
    name: '恋愛モンスター',
    description: '恋愛に情熱的でエネルギッシュなタイプ',
    icon: Icons.local_fire_department,
    emoji: '🔥',
  ),
  LoveType(
    code: 'FCPE',
    name: '忠犬ハチ公',
    description: '一途で誠実、深い愛情を持つタイプ',
    icon: Icons.pets,
    emoji: '🐕',
  ),
  // Row 2 - F系統続き
  LoveType(
    code: 'FARO',
    name: '不思議生命体',
    description: '独特な魅力とミステリアスな雰囲気を持つタイプ',
    icon: Icons.blur_on,
    emoji: '✨',
  ),
  LoveType(
    code: 'FARE',
    name: '敏腕マネージャー',
    description: '相手をサポートし導く力を持つタイプ',
    icon: Icons.support_agent,
    emoji: '💼',
  ),
  LoveType(
    code: 'FAPO',
    name: 'デビル天使',
    description: '天使と悪魔の両面を持つ魅力的なタイプ',
    icon: Icons.brightness_6,
    emoji: '😇',
  ),
  LoveType(
    code: 'FAPE',
    name: '最後の恋人',
    description: '運命の相手として深い絆を結ぶタイプ',
    icon: Icons.favorite,
    emoji: '💕',
  ),
  // Row 3 - L系統
  LoveType(
    code: 'LAPE',
    name: 'キャプテンライオン',
    description: '優しさと強さを兼ね備えた真のリーダー',
    icon: Icons.military_tech,
    emoji: '🦁',
  ),
  LoveType(
    code: 'LARO',
    name: '憧れの先輩',
    description: '尊敬を集める頼れる存在',
    icon: Icons.stars,
    emoji: '⭐',
  ),
  LoveType(
    code: 'LARE',
    name: 'カリスマバランサー',
    description: 'バランス感覚に優れたカリスマタイプ',
    icon: Icons.balance,
    emoji: '⚖️',
  ),
  LoveType(
    code: 'LAPO',
    name: 'パーフェクトカメレオン',
    description: '状況に応じて変化できる適応力の高いタイプ',
    icon: Icons.transform,
    emoji: '🦎',
  ),
  // Row 4 - L系統続き
  LoveType(
    code: 'LCRO',
    name: 'ボス猫',
    description: 'リーダーシップと独立性を併せ持つタイプ',
    icon: Icons.workspace_premium,
    emoji: '😼',
  ),
  LoveType(
    code: 'LCRE',
    name: '隠れベイビー',
    description: '内に秘めた可愛らしさを持つタイプ',
    icon: Icons.child_care,
    emoji: '👶',
  ),
  LoveType(
    code: 'LCPO',
    name: '主役体質',
    description: '注目を集める華やかな存在',
    icon: Icons.theater_comedy,
    emoji: '🎭',
  ),
  LoveType(
    code: 'LCPE',
    name: '感情豊かベイビー',
    description: '豊かな感情表現を持つタイプ',
    icon: Icons.sentiment_very_satisfied,
    emoji: '😊',
  ),
];
