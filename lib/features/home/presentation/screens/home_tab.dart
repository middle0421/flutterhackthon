import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../mbti_selection/domain/models/mbti_type.dart';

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
      body: Column(
        children: [
          // ヘッダー
          _HomeHeader(),
          // コンテンツ
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(Dimens.x24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // あなたの恋愛MBTI
                  _MbtiDropdown(
                    label: Strings.homeYourMbti,
                    hint: Strings.homeYourMbtiHint,
                    selectedType: yourMbti,
                    onChanged: (type) {
                      ref.read(yourMbtiProvider.notifier).state = type;
                    },
                  ),
                  SizedBox(height: Dimens.x24),

                  // 相手の恋愛MBTI
                  _MbtiDropdown(
                    label: Strings.homePartnerMbti,
                    hint: Strings.homePartnerMbtiHint,
                    selectedType: partnerMbti,
                    onChanged: (type) {
                      ref.read(partnerMbtiProvider.notifier).state = type;
                    },
                  ),
                  SizedBox(height: Dimens.x24),

                  // LINE履歴セクション
                  _LineHistorySection(
                    hasHistory: lineHistory != null,
                    onTap: () => _showLineHistoryModal(context, ref),
                  ),
                ],
              ),
            ),
          ),
          // 脈あり度を見るボタン
          _SubmitButton(
            isEnabled: canSubmit,
            onTap: () {
              // TODO: 分析画面へ遷移
            },
          ),
        ],
      ),
    );
  }

  void _showLineHistoryModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LineHistoryModal(
        onSubmit: (text) {
          ref.read(lineHistoryProvider.notifier).state = text;
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryPink.withValues(alpha: 0.1),
            AppColors.backgroundLight,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.all(Dimens.x24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Strings.homeTitle,
                style: TextStyle(
                  fontSize: TextSizes.extraLarge,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              SizedBox(height: Dimens.x4),
              Text(
                Strings.homeSubtitle,
                style: TextStyle(
                  fontSize: TextSizes.small,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MbtiDropdown extends StatelessWidget {
  final String label;
  final String hint;
  final LoveType? selectedType;
  final ValueChanged<LoveType?> onChanged;

  const _MbtiDropdown({
    required this.label,
    required this.hint,
    required this.selectedType,
    required this.onChanged,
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
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Dimens.x16),
            border: Border.all(
              color: selectedType != null
                  ? AppColors.primaryPink
                  : Colors.grey.shade200,
              width: selectedType != null ? 2 : 1,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<LoveType>(
              value: selectedType,
              hint: Padding(
                padding: EdgeInsets.symmetric(horizontal: Dimens.x16),
                child: Text(
                  hint,
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
              isExpanded: true,
              icon: Padding(
                padding: EdgeInsets.only(right: Dimens.x16),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.grey.shade400,
                ),
              ),
              padding: EdgeInsets.symmetric(vertical: Dimens.x4),
              borderRadius: BorderRadius.circular(Dimens.x16),
              items: loveTypes.map((type) {
                return DropdownMenuItem<LoveType>(
                  value: type,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimens.x16),
                    child: Row(
                      children: [
                        Icon(type.icon, size: Dimens.x20, color: AppColors.primaryPink),
                        SizedBox(width: Dimens.x12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${type.code} - ${type.name}',
                                style: TextStyle(
                                  fontSize: TextSizes.medium,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              selectedItemBuilder: (context) {
                return loveTypes.map((type) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimens.x16),
                    child: Row(
                      children: [
                        Icon(type.icon, size: Dimens.x20, color: AppColors.primaryPink),
                        SizedBox(width: Dimens.x12),
                        Text(
                          '${type.code} - ${type.name}',
                          style: TextStyle(
                            fontSize: TextSizes.medium,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList();
              },
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _LineHistorySection extends StatelessWidget {
  final bool hasHistory;
  final VoidCallback onTap;

  const _LineHistorySection({
    required this.hasHistory,
    required this.onTap,
  });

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
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: Dimens.x12),
                side: BorderSide(color: Colors.grey.shade300),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimens.x12),
                ),
              ),
              child: Text(
                hasHistory ? Strings.homeLineHistoryAdded : Strings.homeAddLineHistory,
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  color: hasHistory ? AppColors.primaryPink : Colors.grey.shade600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onTap;

  const _SubmitButton({
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(Dimens.x24),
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
              backgroundColor: isEnabled ? AppColors.primaryPink : Colors.grey.shade300,
              foregroundColor: isEnabled ? Colors.white : Colors.grey.shade500,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimens.x32),
              ),
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }
}

class _LineHistoryModal extends StatefulWidget {
  final ValueChanged<String> onSubmit;

  const _LineHistoryModal({required this.onSubmit});

  @override
  State<_LineHistoryModal> createState() => _LineHistoryModalState();
}

class _LineHistoryModalState extends State<_LineHistoryModal> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(Dimens.x16),
      padding: EdgeInsets.all(Dimens.x24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Strings.lineHistoryModalTitle,
            style: TextStyle(
              fontSize: TextSizes.large,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          SizedBox(height: Dimens.x4),
          Text(
            Strings.lineHistoryModalDescription,
            style: TextStyle(
              fontSize: TextSizes.small,
              color: Colors.grey.shade500,
            ),
          ),
          SizedBox(height: Dimens.x24),

          // ファイルアップロード
          _UploadButton(
            onTap: () {
              // TODO: ファイル選択
            },
          ),
          SizedBox(height: Dimens.x16),

          // または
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

          // テキスト入力
          Container(
            height: 150,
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
                  widget.onSubmit(text);
                }
              },
            ),
          ),
          SizedBox(height: Dimens.x24),

          // キャンセル
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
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
