/// 相手の反応予測（温度感別）
class ExpectedReactions {
  final String good; // 🔥 好感触
  final String neutral; // 😊 普通
  final String bad; // 😅 微妙

  const ExpectedReactions({
    required this.good,
    required this.neutral,
    required this.bad,
  });

  factory ExpectedReactions.fromJson(Map<String, dynamic> json) {
    return ExpectedReactions(
      good: json['good'] as String? ?? '',
      neutral: json['neutral'] as String? ?? '',
      bad: json['bad'] as String? ?? '',
    );
  }

  bool get isEmpty => good.isEmpty && neutral.isEmpty && bad.isEmpty;
}

/// 返信提案のモデル
class SuggestionResult {
  final String emoji;
  final String title;
  final String suggestedMessage;
  final List<String> tips;
  final ExpectedReactions expectedReactions;

  const SuggestionResult({
    required this.emoji,
    required this.title,
    required this.suggestedMessage,
    required this.tips,
    required this.expectedReactions,
  });

  factory SuggestionResult.fromJson(Map<String, dynamic> json) {
    return SuggestionResult(
      emoji: json['emoji'] as String? ?? '💡',
      title: json['title'] as String? ?? '提案',
      suggestedMessage: json['suggestedMessage'] as String? ?? '',
      tips: (json['tips'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      expectedReactions: json['expectedReactions'] != null
          ? ExpectedReactions.fromJson(
              json['expectedReactions'] as Map<String, dynamic>)
          : const ExpectedReactions(good: '', neutral: '', bad: ''),
    );
  }
}
