import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../../core/widgets/loading_state.dart';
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
        return LoadingState.pink(
          title: Strings.suggestionLoading,
          subtitle: Strings.suggestionLoadingSubtitle,
        );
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


class _ResultState extends StatelessWidget {
  final SuggestionState state;

  const _ResultState({required this.state});

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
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

          // 注意メッセージ
          Container(
            padding: EdgeInsets.all(Dimens.x16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5F0),
              borderRadius: BorderRadius.circular(Dimens.x12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: Dimens.x24,
                  color: const Color(0xFFFF9800),
                ),
                SizedBox(width: Dimens.x12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '必ず内容を確認してから送信してください',
                        style: TextStyle(
                          fontSize: TextSizes.medium,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFE65100),
                        ),
                      ),
                      SizedBox(height: Dimens.x4),
                      Text(
                        '送信による結果について、当アプリは責任を負いかねます。',
                        style: TextStyle(
                          fontSize: TextSizes.small,
                          color: const Color(0xFFBF360C),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: Dimens.x16),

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
                onCopy: () => _copyToClipboard(suggestion.suggestedMessage),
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

class _SuggestionResultCard extends StatefulWidget {
  final SuggestionResult suggestion;
  final VoidCallback onCopy;

  const _SuggestionResultCard({
    required this.suggestion,
    required this.onCopy,
  });

  @override
  State<_SuggestionResultCard> createState() => _SuggestionResultCardState();
}

class _SuggestionResultCardState extends State<_SuggestionResultCard> {
  bool _isCopied = false;

  void _handleCopy() {
    widget.onCopy();
    setState(() => _isCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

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
                widget.suggestion.emoji,
                style: TextStyle(fontSize: TextSizes.large),
              ),
              SizedBox(width: Dimens.x8),
              Text(
                widget.suggestion.title,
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
                  widget.suggestion.suggestedMessage,
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    color: Colors.grey.shade800,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: Dimens.x12),
                GestureDetector(
                  onTap: _isCopied ? null : _handleCopy,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimens.x12,
                      vertical: Dimens.x8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primaryPurple,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(Dimens.x8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isCopied ? Icons.check : Icons.copy_outlined,
                          size: Dimens.x16,
                          color: AppColors.primaryPurple,
                        ),
                        SizedBox(width: Dimens.x4),
                        Text(
                          _isCopied ? 'コピーしました！' : Strings.correctionCopy,
                          style: TextStyle(
                            fontSize: TextSizes.small,
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: Dimens.x12),

          // ポイント
          ...widget.suggestion.tips.map((tip) => Padding(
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

          // 相手の予想リアクション（温度感別）
          if (!widget.suggestion.expectedReactions.isEmpty) ...[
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
                  _ReactionRow(
                    emoji: '🔥',
                    label: '好感触',
                    reaction: widget.suggestion.expectedReactions.good,
                  ),
                  SizedBox(height: Dimens.x8),
                  _ReactionRow(
                    emoji: '😊',
                    label: '普通',
                    reaction: widget.suggestion.expectedReactions.neutral,
                  ),
                  SizedBox(height: Dimens.x8),
                  _ReactionRow(
                    emoji: '😅',
                    label: '微妙',
                    reaction: widget.suggestion.expectedReactions.bad,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReactionRow extends StatelessWidget {
  final String emoji;
  final String label;
  final String reaction;

  const _ReactionRow({
    required this.emoji,
    required this.label,
    required this.reaction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$emoji $label: ',
          style: TextStyle(
            fontSize: TextSizes.small,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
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
