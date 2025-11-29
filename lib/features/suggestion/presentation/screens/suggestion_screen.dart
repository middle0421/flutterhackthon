import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../domain/models/suggestion_result.dart';
import '../providers/suggestion_provider.dart';

class SuggestionScreen extends ConsumerWidget {
  const SuggestionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(suggestionProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const _SuggestionAppBar(),
      body: _buildBody(context, ref, state),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, SuggestionState state) {
    switch (state.status) {
      case SuggestionStatus.initial:
        return const SizedBox.shrink();
      case SuggestionStatus.loading:
        return const _LoadingState();
      case SuggestionStatus.success:
        return _ResultState(state: state);
      case SuggestionStatus.error:
        return _ErrorState(state: state);
    }
  }
}

class _SuggestionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _SuggestionAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Padding(
        padding: EdgeInsets.all(Dimens.x8),
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: AppDecorations.buttonShadow,
            ),
            child: Icon(
              Icons.arrow_back,
              color: Colors.grey.shade700,
              size: Dimens.x24,
            ),
          ),
        ),
      ),
      title: Text(
        Strings.suggestionTitle,
        style: TextStyle(
          fontSize: TextSizes.large,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade800,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.primaryPurple.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Dimens.x24),
            ),
            child: Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
                ),
              ),
            ),
          ),
          SizedBox(height: Dimens.x24),
          Text(
            Strings.suggestionLoading,
            style: TextStyle(
              fontSize: TextSizes.large,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          SizedBox(height: Dimens.x8),
          Text(
            Strings.suggestionLoadingSubtitle,
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultState extends StatelessWidget {
  final SuggestionState state;

  const _ResultState({required this.state});

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(Strings.correctionCopied),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.primaryPurple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Dimens.x24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 相手からのメッセージ
          _ReceivedMessageCard(message: state.receivedMessage),
          SizedBox(height: Dimens.x24),

          // 提案ヘッダー
          Row(
            children: [
              Text(
                '💡',
                style: TextStyle(fontSize: TextSizes.large),
              ),
              SizedBox(width: Dimens.x8),
              Text(
                Strings.suggestionCount(state.suggestions.length),
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),

          // 提案カード
          ...state.suggestions.map((suggestion) => _SuggestionResultCard(
                suggestion: suggestion,
                onCopy: () => _copyToClipboard(context, suggestion.suggestedMessage),
              )),
        ],
      ),
    );
  }
}

class _ReceivedMessageCard extends StatelessWidget {
  final String message;

  const _ReceivedMessageCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Dimens.x16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Strings.suggestionReceivedLabel,
            style: TextStyle(
              fontSize: TextSizes.small,
              color: Colors.grey.shade500,
            ),
          ),
          SizedBox(height: Dimens.x8),
          Text(
            message,
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionResultCard extends StatelessWidget {
  final SuggestionResult suggestion;
  final VoidCallback onCopy;

  const _SuggestionResultCard({
    required this.suggestion,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: Dimens.x16),
      padding: EdgeInsets.all(Dimens.x16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // タイトル
          Row(
            children: [
              Text(
                suggestion.emoji,
                style: TextStyle(fontSize: TextSizes.large),
              ),
              SizedBox(width: Dimens.x8),
              Text(
                suggestion.title,
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x12),

          // 提案メッセージ
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(Dimens.x16),
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Dimens.x12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.suggestedMessage,
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    color: Colors.grey.shade800,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: Dimens.x12),
                GestureDetector(
                  onTap: onCopy,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.copy,
                        size: Dimens.x16,
                        color: AppColors.primaryPurple,
                      ),
                      SizedBox(width: Dimens.x4),
                      Text(
                        Strings.correctionCopy,
                        style: TextStyle(
                          fontSize: TextSizes.small,
                          color: AppColors.primaryPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: Dimens.x12),

          // ポイント
          ...suggestion.tips.map((tip) => Padding(
                padding: EdgeInsets.only(bottom: Dimens.x8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: Dimens.x8),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: Dimens.x8),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          fontSize: TextSizes.small,
                          color: Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),

          // 相手の予想リアクション
          if (suggestion.expectedReactions.isNotEmpty) ...[
            SizedBox(height: Dimens.x8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(Dimens.x12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(Dimens.x8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Strings.suggestionExpectedReaction,
                    style: TextStyle(
                      fontSize: TextSizes.extraSmall,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  SizedBox(height: Dimens.x8),
                  ...suggestion.expectedReactions.asMap().entries.map((entry) {
                    final index = entry.key;
                    final reaction = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index < suggestion.expectedReactions.length - 1
                            ? Dimens.x8
                            : 0,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}. ',
                            style: TextStyle(
                              fontSize: TextSizes.small,
                              color: AppColors.primaryPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              reaction,
                              style: TextStyle(
                                fontSize: TextSizes.small,
                                color: Colors.grey.shade700,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorState extends ConsumerWidget {
  final SuggestionState state;

  const _ErrorState({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Dimens.x24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade300,
            ),
            SizedBox(height: Dimens.x16),
            Text(
              Strings.correctionErrorTitle,
              style: TextStyle(
                fontSize: TextSizes.large,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            SizedBox(height: Dimens.x8),
            Text(
              state.errorMessage ?? Strings.correctionErrorRetry,
              style: TextStyle(
                fontSize: TextSizes.small,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Dimens.x24),
            ElevatedButton(
              onPressed: () {
                ref.read(suggestionProvider.notifier).reset();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimens.x32),
                ),
              ),
              child: Text(Strings.correctionBack),
            ),
          ],
        ),
      ),
    );
  }
}
