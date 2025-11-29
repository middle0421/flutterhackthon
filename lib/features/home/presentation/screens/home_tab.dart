import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../mbti_selection/domain/models/mbti_type.dart';
import '../../../mbti_selection/presentation/screens/mbti_selection_screen.dart';
import 'diagnosis_result_screen.dart';

// 自分のMBTI
final yourMbtiProvider = StateProvider<LoveType?>((ref) => null);
// 相手のMBTI
final partnerMbtiProvider = StateProvider<LoveType?>((ref) => null);
// LINE履歴
final lineHistoryProvider = StateProvider<String?>((ref) => null);

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yourMbti = ref.watch(yourMbtiProvider);
    final partnerMbti = ref.watch(partnerMbtiProvider);
    final lineHistory = ref.watch(lineHistoryProvider);
    final canSubmit = yourMbti != null && partnerMbti != null;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        centerTitle: false,
        title: Text(
          Strings.homeTitle,
          style: TextStyle(
            fontSize: TextSizes.large,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
      ),
      body: Column(
        children: [
          // コンテンツ
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: Dimens.x24,
                right: Dimens.x24,
                top: Dimens.x24,
                bottom: Dimens.x80,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // あなたの恋愛MBTI
                  _MbtiSelector(
                    label: Strings.homeYourMbti,
                    hint: Strings.homeYourMbtiHint,
                    selectedType: yourMbti,
                    onTap: () async {
                      final result = await Navigator.push<LoveType>(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => LoveTypeSelectionScreen(
                                title: Strings.homeYourMbti,
                                initialSelection: yourMbti,
                              ),
                        ),
                      );
                      if (result != null) {
                        ref.read(yourMbtiProvider.notifier).state = result;
                      }
                    },
                  ),
                  SizedBox(height: Dimens.x24),

                  // 相手の恋愛MBTI
                  _MbtiSelector(
                    label: Strings.homePartnerMbti,
                    hint: Strings.homePartnerMbtiHint,
                    selectedType: partnerMbti,
                    onTap: () async {
                      final result = await Navigator.push<LoveType>(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => LoveTypeSelectionScreen(
                                title: Strings.homePartnerMbti,
                                initialSelection: partnerMbti,
                              ),
                        ),
                      );
                      if (result != null) {
                        ref.read(partnerMbtiProvider.notifier).state = result;
                      }
                    },
                  ),
                  SizedBox(height: Dimens.x24),

                  // LINE履歴セクション
                  _LineHistorySection(
                    hasHistory: lineHistory != null,
                    onHistoryChanged: (text) {
                      ref.read(lineHistoryProvider.notifier).state = text;
                    },
                  ),
                ],
              ),
            ),
          ),
          // 脈あり度を見るボタン
          _SubmitButton(
            isEnabled: canSubmit,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DiagnosisResultScreen(
                    yourMbti: yourMbti!,
                    partnerMbti: partnerMbti!,
                    lineHistory: lineHistory,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MbtiSelector extends StatelessWidget {
  final String label;
  final String hint;
  final LoveType? selectedType;
  final VoidCallback onTap;

  const _MbtiSelector({
    required this.label,
    required this.hint,
    required this.selectedType,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            SizedBox(width: Dimens.x4),
            Text(
              '*',
              style: TextStyle(
                fontSize: TextSizes.medium,
                color: AppColors.primaryPink,
              ),
            ),
          ],
        ),
        SizedBox(height: Dimens.x8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Dimens.x16,
              vertical: Dimens.x16,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Dimens.x16),
              border: Border.all(
                color:
                    selectedType != null
                        ? AppColors.primaryPink
                        : Colors.grey.shade200,
                width: selectedType != null ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                if (selectedType != null) ...[
                  // 絵文字
                  Text(
                    selectedType!.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                  SizedBox(width: Dimens.x12),
                ],
                Expanded(
                  child:
                      selectedType != null
                          ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                selectedType!.name,
                                style: TextStyle(
                                  fontSize: TextSizes.medium,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              Text(
                                selectedType!.code,
                                style: TextStyle(
                                  fontSize: TextSizes.small,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          )
                          : Text(
                            hint,
                            style: TextStyle(
                              fontSize: TextSizes.medium,
                              color: Colors.grey.shade400,
                            ),
                          ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LineHistorySection extends StatefulWidget {
  final bool hasHistory;
  final ValueChanged<String?> onHistoryChanged;

  const _LineHistorySection({
    required this.hasHistory,
    required this.onHistoryChanged,
  });

  @override
  State<_LineHistorySection> createState() => _LineHistorySectionState();
}

class _LineHistorySectionState extends State<_LineHistorySection> {
  bool _isExpanded = false;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.x16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Strings.homeLineHistoryTitle,
            style: TextStyle(
              fontSize: TextSizes.medium,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          SizedBox(height: Dimens.x4),
          Text(
            Strings.homeLineHistoryDescription,
            style: TextStyle(
              fontSize: TextSizes.small,
              color: Colors.grey.shade500,
            ),
          ),
          SizedBox(height: Dimens.x16),

          if (!_isExpanded) ...[
            // 閉じている状態
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => setState(() => _isExpanded = true),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: Dimens.x12),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimens.x12),
                  ),
                ),
                child: Text(
                  widget.hasHistory
                      ? Strings.homeLineHistoryAdded
                      : Strings.homeAddLineHistory,
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    color:
                        widget.hasHistory
                            ? AppColors.primaryPink
                            : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          ] else ...[
            // 開いている状態
            _UploadButton(
              onTap: () {
                // TODO: ファイル選択
              },
            ),
            SizedBox(height: Dimens.x16),
            Center(
              child: Text(
                Strings.lineHistoryOr,
                style: TextStyle(
                  fontSize: TextSizes.small,
                  color: Colors.grey.shade400,
                ),
              ),
            ),
            SizedBox(height: Dimens.x16),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Dimens.x16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: Strings.lineHistoryPasteHint,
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
                onChanged: (text) {
                  if (text.trim().isNotEmpty) {
                    widget.onHistoryChanged(text);
                  }
                },
              ),
            ),
            SizedBox(height: Dimens.x16),
            Center(
              child: TextButton(
                onPressed: () {
                  setState(() => _isExpanded = false);
                },
                child: Text(
                  Strings.lineHistoryCancel,
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onTap;

  const _SubmitButton({required this.isEnabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.x24,
        vertical: Dimens.x12,
      ),
      child: SizedBox(
        width: double.infinity,
        height: Dimens.x56,
        child: ElevatedButton.icon(
          onPressed: isEnabled ? onTap : null,
          icon: Icon(Icons.favorite_outline, size: Dimens.x20),
          label: Text(
            Strings.homeSubmitButton,
            style: TextStyle(
              fontSize: TextSizes.medium,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isEnabled ? AppColors.primaryPink : Colors.grey.shade300,
            foregroundColor: isEnabled ? Colors.white : Colors.grey.shade500,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimens.x32),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}

class _UploadButton extends StatelessWidget {
  final VoidCallback onTap;

  const _UploadButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(Dimens.x16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimens.x16),
          border: Border.all(
            color: AppColors.primaryPink.withValues(alpha: 0.3),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
          color: AppColors.primaryPink.withValues(alpha: 0.05),
        ),
        child: Row(
          children: [
            Container(
              width: Dimens.x48,
              height: Dimens.x48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Dimens.x12),
              ),
              child: Icon(
                Icons.upload_outlined,
                color: Colors.grey.shade400,
                size: Dimens.x24,
              ),
            ),
            SizedBox(width: Dimens.x16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Strings.lineHistoryUpload,
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: Dimens.x2),
                  Text(
                    Strings.lineHistoryUploadFormat,
                    style: TextStyle(
                      fontSize: TextSizes.small,
                      color: AppColors.primaryPink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
