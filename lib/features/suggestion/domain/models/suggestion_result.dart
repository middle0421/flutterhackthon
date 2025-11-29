/// 返信提案のモデル
class SuggestionResult {
  final String emoji;
  final String title;
  final String suggestedMessage;
  final List<String> tips;
  final List<String> expectedReactions;

  const SuggestionResult({
    required this.emoji,
    required this.title,
    required this.suggestedMessage,
    required this.tips,
    this.expectedReactions = const [],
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
      expectedReactions: (json['expectedReactions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
