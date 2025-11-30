import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models/diagnosis_result.dart';
import '../../mbti_selection/domain/models/mbti_type.dart';

/// 診断結果の保存データ
class SavedDiagnosisData {
  final LoveType yourMbti;
  final LoveType partnerMbti;
  final DiagnosisResult result;
  final String? recentContext;
  final String? lineHistory;

  const SavedDiagnosisData({
    required this.yourMbti,
    required this.partnerMbti,
    required this.result,
    this.recentContext,
    this.lineHistory,
  });

  factory SavedDiagnosisData.fromJson(Map<String, dynamic> json) {
    return SavedDiagnosisData(
      yourMbti: LoveType.fromCode(json['yourMbtiCode'] as String),
      partnerMbti: LoveType.fromCode(json['partnerMbtiCode'] as String),
      result: DiagnosisResult.fromJson(
        json['result'] as Map<String, dynamic>,
      ),
      recentContext: json['recentContext'] as String?,
      lineHistory: json['lineHistory'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'yourMbtiCode': yourMbti.code,
      'partnerMbtiCode': partnerMbti.code,
      'result': result.toJson(),
      'recentContext': recentContext,
      'lineHistory': lineHistory,
    };
  }
}

/// 診断結果の永続化ストレージ
class DiagnosisStorage {
  static const _key = 'saved_diagnosis_data';

  /// 診断結果を保存
  Future<void> save(SavedDiagnosisData data) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(data.toJson());
    await prefs.setString(_key, jsonString);
  }

  /// 保存された診断結果を読み込み
  Future<SavedDiagnosisData?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return null;

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return SavedDiagnosisData.fromJson(json);
    } catch (e) {
      // パースエラー時はnullを返す
      return null;
    }
  }

  /// 診断結果を削除
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
