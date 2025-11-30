import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../domain/models/correction_suggestion.dart';
import '../providers/correction_provider.dart';

class CorrectionScreen extends ConsumerStatefulWidget {
  final bool showBackButton;

  const CorrectionScreen({super.key, this.showBackButton = false});

  @override
  ConsumerState<CorrectionScreen> createState() => _CorrectionScreenState();
}

class _CorrectionScreenState extends ConsumerState<CorrectionScreen> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!_hasText) return;
    ref
        .read(correctionProvider.notifier)
        .submitForCorrection(_controller.text.trim());
  }

  void _editMessage(String originalMessage) {
    _controller.text = originalMessage;
    ref.read(correctionProvider.notifier).backToEdit();
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(correctionProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: _buildAppBar(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: _buildBody(state),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading:
          widget.showBackButton
              ? Padding(
                padding: EdgeInsets.all(Dimens.x8),
                child: GestureDetector(
                  onTap: () {
                    ref.read(correctionProvider.notifier).reset();
                    Navigator.of(context).pop();
                  },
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
              )
              : null,
      title: Text(
        '返信の添削',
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
          color: AppColors.primaryPink.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  Widget _buildBody(CorrectionState state) {
    switch (state.status) {
      case CorrectionStatus.initial:
        return _buildInputState();
      case CorrectionStatus.loading:
        return _buildLoadingState();
      case CorrectionStatus.success:
        return _buildResultState(state);
      case CorrectionStatus.error:
        return _buildErrorState(state);
    }
  }

  Widget _buildInputState() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(Dimens.x24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '送りたいメッセージを入力してください',
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: Dimens.x16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(Dimens.x16),
                    border: Border.all(
                      color: AppColors.primaryPink.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText: '例：今日暇だったら映画でも見に行かない？',
                      hintStyle: TextStyle(
                        fontSize: TextSizes.medium,
                        color: Colors.grey.shade400,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(Dimens.x16),
                    ),
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                SizedBox(height: Dimens.x16),
                // 注意メッセージ
                Container(
                  padding: EdgeInsets.all(Dimens.x16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9E6),
                    borderRadius: BorderRadius.circular(Dimens.x12),
                    border: Border.all(
                      color: const Color(0xFFFFE082),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: Dimens.x20,
                        color: const Color(0xFFFFB300),
                      ),
                      SizedBox(width: Dimens.x12),
                      Expanded(
                        child: Text(
                          'AIが提案するメッセージは参考です。必ず内容を確認してから送信してくださいね✨',
                          style: TextStyle(
                            fontSize: TextSizes.small,
                            color: const Color(0xFF8D6E00),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(Dimens.x24),
            child: SizedBox(
              width: double.infinity,
              height: Dimens.x50,
              child: ElevatedButton(
                onPressed: _hasText ? _onSubmit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _hasText ? AppColors.primaryPink : Colors.grey.shade300,
                  foregroundColor:
                      _hasText ? Colors.white : Colors.grey.shade500,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimens.x32),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'AIに添削してもらう',
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return LoadingState.purple(
      title: Strings.correctionLoading,
      subtitle: Strings.correctionLoadingSubtitle,
    );
  }

  Widget _buildResultState(CorrectionState state) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Dimens.x24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 元のメッセージ
          GestureDetector(
            onTap: () => _editMessage(state.originalMessage),
            child: Container(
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
                    state.originalMessage,
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: Dimens.x8),
                  Text(
                    'タップして編集',
                    style: TextStyle(
                      fontSize: TextSizes.small,
                      color: AppColors.primaryPink,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
                  size: Dimens.x20,
                  color: const Color(0xFFFF9800),
                ),
                SizedBox(width: Dimens.x6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '必ず内容を確認してから送信してください',
                        style: TextStyle(
                          fontSize: TextSizes.small,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFE65100),
                        ),
                      ),
                      SizedBox(height: Dimens.x4),
                      Text(
                        '送信による結果について、当アプリは責任を負いかねます。',
                        style: TextStyle(
                          fontSize: TextSizes.extraSmall,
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

          // 改善案ヘッダー
          Row(
            children: [
              Text('✨', style: TextStyle(fontSize: TextSizes.large)),
              SizedBox(width: Dimens.x8),
              Text(
                '${state.suggestions.length}パターンの改善案を考えました',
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
          ...state.suggestions.map(
            (suggestion) => _SuggestionCard(
              suggestion: suggestion,
              onCopy: () => _copyToClipboard(suggestion.correctedMessage),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(CorrectionState state) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Dimens.x24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            SizedBox(height: Dimens.x16),
            Text(
              'エラーが発生しました',
              style: TextStyle(
                fontSize: TextSizes.large,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            SizedBox(height: Dimens.x8),
            Text(
              state.errorMessage ?? '再度お試しください',
              style: TextStyle(
                fontSize: TextSizes.small,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Dimens.x24),
            ElevatedButton(
              onPressed: () {
                ref.read(correctionProvider.notifier).backToEdit();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimens.x32),
                ),
              ),
              child: const Text('戻る'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatefulWidget {
  final CorrectionSuggestion suggestion;
  final VoidCallback onCopy;

  const _SuggestionCard({required this.suggestion, required this.onCopy});

  @override
  State<_SuggestionCard> createState() => _SuggestionCardState();
}

class _SuggestionCardState extends State<_SuggestionCard> {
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

          // 添削後のメッセージ
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(Dimens.x16),
            decoration: BoxDecoration(
              color: AppColors.primaryPink.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Dimens.x12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.suggestion.correctedMessage,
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
                        color: AppColors.primaryPink,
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
                          color: AppColors.primaryPink,
                        ),
                        SizedBox(width: Dimens.x4),
                        Text(
                          _isCopied ? 'コピーしました！' : 'コピー',
                          style: TextStyle(
                            fontSize: TextSizes.small,
                            color: AppColors.primaryPink,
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
          ...widget.suggestion.tips.map(
            (tip) => Padding(
              padding: EdgeInsets.only(bottom: Dimens.x8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(top: Dimens.x8),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primaryPink,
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
            ),
          ),

          // 返信予測（温度感別）
          if (!widget.suggestion.replyPredictions.isEmpty) ...[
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
                    '返信予測',
                    style: TextStyle(
                      fontSize: TextSizes.extraSmall,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  SizedBox(height: Dimens.x8),
                  _PredictionRow(
                    emoji: '🔥',
                    label: '好感触',
                    prediction: widget.suggestion.replyPredictions.good,
                  ),
                  SizedBox(height: Dimens.x8),
                  _PredictionRow(
                    emoji: '😊',
                    label: '普通',
                    prediction: widget.suggestion.replyPredictions.neutral,
                  ),
                  SizedBox(height: Dimens.x8),
                  _PredictionRow(
                    emoji: '😅',
                    label: '微妙',
                    prediction: widget.suggestion.replyPredictions.bad,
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

class _PredictionRow extends StatelessWidget {
  final String emoji;
  final String label;
  final String prediction;

  const _PredictionRow({
    required this.emoji,
    required this.label,
    required this.prediction,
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
            prediction,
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
