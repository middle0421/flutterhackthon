/// 添削提案のモデル
class CorrectionSuggestion {
  final String emoji;
  final String title;
  final String correctedMessage;
  final List<String> tips;
  final List<String> replyPredictions;

  const CorrectionSuggestion({
    required this.emoji,
    required this.title,
    required this.correctedMessage,
    required this.tips,
    this.replyPredictions = const [],
  });

  factory CorrectionSuggestion.fromJson(Map<String, dynamic> json) {
    return CorrectionSuggestion(
      emoji: json['emoji'] as String? ?? '💡',
      title: json['title'] as String? ?? '改善案',
      correctedMessage: json['correctedMessage'] as String? ?? '',
      tips: (json['tips'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      replyPredictions: (json['replyPredictions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
