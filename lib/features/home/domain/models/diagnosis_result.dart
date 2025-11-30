/// 診断結果のアプローチアイテム
class DiagnosisApproach {
  final String title;
  final String description;

  const DiagnosisApproach({required this.title, required this.description});

  factory DiagnosisApproach.fromJson(Map<String, dynamic> json) {
    return DiagnosisApproach(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
    };
  }
}

/// 診断結果のモデル
class DiagnosisResult {
  final int compatibilityScore;
  final String compatibilityTitle;
  final List<String> compatibilityPoints;
  final List<DiagnosisApproach> approaches;
  final String summary;

  const DiagnosisResult({
    required this.compatibilityScore,
    required this.compatibilityTitle,
    required this.compatibilityPoints,
    required this.approaches,
    required this.summary,
  });

  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    return DiagnosisResult(
      compatibilityScore: json['compatibilityScore'] as int? ?? 50,
      compatibilityTitle: json['compatibilityTitle'] as String? ?? '診断中',
      compatibilityPoints:
          (json['compatibilityPoints'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      approaches:
          (json['approaches'] as List<dynamic>?)
              ?.map(
                (e) => DiagnosisApproach.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      summary: json['summary'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'compatibilityScore': compatibilityScore,
      'compatibilityTitle': compatibilityTitle,
      'compatibilityPoints': compatibilityPoints,
      'approaches': approaches.map((e) => e.toJson()).toList(),
      'summary': summary,
    };
  }
}
