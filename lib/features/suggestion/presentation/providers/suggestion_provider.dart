import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/presentation/screens/home_tab.dart';
import '../../data/suggestion_repository.dart';
import '../../domain/models/suggestion_result.dart';

// Repository provider
final suggestionRepositoryProvider = Provider<SuggestionRepository>((ref) {
  return SuggestionRepository();
});

// 提案状態
enum SuggestionStatus { initial, loading, success, error }

class SuggestionState {
  final SuggestionStatus status;
  final String receivedMessage;
  final List<SuggestionResult> suggestions;
  final String? errorMessage;

  const SuggestionState({
    this.status = SuggestionStatus.initial,
    this.receivedMessage = '',
    this.suggestions = const [],
    this.errorMessage,
  });

  SuggestionState copyWith({
    SuggestionStatus? status,
    String? receivedMessage,
    List<SuggestionResult>? suggestions,
    String? errorMessage,
  }) {
    return SuggestionState(
      status: status ?? this.status,
      receivedMessage: receivedMessage ?? this.receivedMessage,
      suggestions: suggestions ?? this.suggestions,
      errorMessage: errorMessage,
    );
  }
}

class SuggestionNotifier extends StateNotifier<SuggestionState> {
  final SuggestionRepository _repository;
  final Ref _ref;

  SuggestionNotifier(this._repository, this._ref) : super(const SuggestionState());

  Future<void> submitForSuggestion(String message) async {
    state = state.copyWith(
      status: SuggestionStatus.loading,
      receivedMessage: message,
    );

    try {
      // タイプ情報と最近の出来事を取得
      final yourMbti = _ref.read(yourMbtiProvider);
      final partnerMbti = _ref.read(partnerMbtiProvider);
      final recentContext = _ref.read(recentContextProvider);

      final suggestions = await _repository.getSuggestions(
        message,
        yourTypeCode: yourMbti?.code,
        partnerTypeCode: partnerMbti?.code,
        recentContext: recentContext,
      );
      state = state.copyWith(
        status: SuggestionStatus.success,
        suggestions: suggestions,
      );
    } catch (e) {
      state = state.copyWith(
        status: SuggestionStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    state = const SuggestionState();
  }

  void backToEdit() {
    state = state.copyWith(
      status: SuggestionStatus.initial,
    );
  }
}

final suggestionProvider =
    StateNotifierProvider<SuggestionNotifier, SuggestionState>((ref) {
  final repository = ref.watch(suggestionRepositoryProvider);
  return SuggestionNotifier(repository, ref);
});
