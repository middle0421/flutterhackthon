/// 相性点数に基づくタイトルを取得
String getCompatibilityTitleFromScore(int score) {
  if (score >= 90) {
    return '運命の相手!';
  } else if (score >= 80) {
    return '相性バツグン!';
  } else if (score >= 70) {
    return '良い相性';
  } else if (score >= 60) {
    return 'まあまあの相性';
  } else if (score >= 50) {
    return '努力次第';
  } else {
    return '要注意';
  }
}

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
    final score = json['compatibilityScore'] as int? ?? 50;
    return DiagnosisResult(
      compatibilityScore: score,
      // スコアから内部ロジックでタイトルを決定（AIの出力は無視）
      compatibilityTitle: getCompatibilityTitleFromScore(score),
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
