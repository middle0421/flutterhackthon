/// 返信予測（温度感別）
class ReplyPredictions {
  final String good; // 🔥 好感触
  final String neutral; // 😊 普通
  final String bad; // 😅 微妙

  const ReplyPredictions({
    required this.good,
    required this.neutral,
    required this.bad,
  });

  factory ReplyPredictions.fromJson(Map<String, dynamic> json) {
    return ReplyPredictions(
      good: json['good'] as String? ?? '',
      neutral: json['neutral'] as String? ?? '',
      bad: json['bad'] as String? ?? '',
    );
  }

  bool get isEmpty => good.isEmpty && neutral.isEmpty && bad.isEmpty;
}

/// 添削提案のモデル
class CorrectionSuggestion {
  final String emoji;
  final String title;
  final String correctedMessage;
  final List<String> tips;
  final ReplyPredictions replyPredictions;

  const CorrectionSuggestion({
    required this.emoji,
    required this.title,
    required this.correctedMessage,
    required this.tips,
    required this.replyPredictions,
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
      replyPredictions: json['replyPredictions'] != null
          ? ReplyPredictions.fromJson(
              json['replyPredictions'] as Map<String, dynamic>)
          : const ReplyPredictions(good: '', neutral: '', bad: ''),
    );
  }
}
