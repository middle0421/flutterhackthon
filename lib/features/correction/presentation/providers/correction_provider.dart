import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/presentation/screens/home_tab.dart';
import '../../data/correction_repository.dart';
import '../../domain/models/correction_suggestion.dart';

// Repository provider
final correctionRepositoryProvider = Provider<CorrectionRepository>((ref) {
  return CorrectionRepository();
});

// 添削状態
enum CorrectionStatus { initial, loading, success, error }

class CorrectionState {
  final CorrectionStatus status;
  final String originalMessage;
  final List<CorrectionSuggestion> suggestions;
  final String? errorMessage;

  const CorrectionState({
    this.status = CorrectionStatus.initial,
    this.originalMessage = '',
    this.suggestions = const [],
    this.errorMessage,
  });

  CorrectionState copyWith({
    CorrectionStatus? status,
    String? originalMessage,
    List<CorrectionSuggestion>? suggestions,
    String? errorMessage,
  }) {
    return CorrectionState(
      status: status ?? this.status,
      originalMessage: originalMessage ?? this.originalMessage,
      suggestions: suggestions ?? this.suggestions,
      errorMessage: errorMessage,
    );
  }
}

class CorrectionNotifier extends StateNotifier<CorrectionState> {
  final CorrectionRepository _repository;
  final Ref _ref;

  CorrectionNotifier(this._repository, this._ref) : super(const CorrectionState());

  Future<void> submitForCorrection(String message) async {
    state = state.copyWith(
      status: CorrectionStatus.loading,
      originalMessage: message,
    );

    try {
      // タイプ情報と最近の出来事を取得
      final yourMbti = _ref.read(yourMbtiProvider);
      final partnerMbti = _ref.read(partnerMbtiProvider);
      final recentContext = _ref.read(recentContextProvider);

      final suggestions = await _repository.getCorrectionSuggestions(
        message,
        yourTypeCode: yourMbti?.code,
        partnerTypeCode: partnerMbti?.code,
        recentContext: recentContext,
      );
      state = state.copyWith(
        status: CorrectionStatus.success,
        suggestions: suggestions,
      );
    } catch (e) {
      state = state.copyWith(
        status: CorrectionStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    state = const CorrectionState();
  }

  void backToEdit() {
    state = state.copyWith(
      status: CorrectionStatus.initial,
    );
  }
}

final correctionProvider =
    StateNotifierProvider<CorrectionNotifier, CorrectionState>((ref) {
  final repository = ref.watch(correctionRepositoryProvider);
  return CorrectionNotifier(repository, ref);
});
