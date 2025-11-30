import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../../core/widgets/diagnosis_widgets.dart';
import '../../data/diagnosis_storage.dart';
import '../../domain/models/diagnosis_result.dart';
import '../../../mbti_selection/domain/models/mbti_type.dart';
import '../../../mbti_selection/presentation/screens/mbti_selection_screen.dart';
import 'diagnosis_result_screen.dart';
import 'main_screen.dart';

// 自分のMBTI
final yourMbtiProvider = StateProvider<LoveType?>((ref) => null);
// 相手のMBTI
final partnerMbtiProvider = StateProvider<LoveType?>((ref) => null);
// LINE履歴
final lineHistoryProvider = StateProvider<String?>((ref) => null);
// 最近のできごと
final recentContextProvider = StateProvider<String?>((ref) => null);
// 診断結果
final diagnosisResultProvider = StateProvider<DiagnosisResult?>((ref) => null);
// 再診断モード（診断結果があるけど入力画面を表示）
final isRediagnosisModeProvider = StateProvider<bool>((ref) => false);
// 診断結果ストレージ
final diagnosisStorageProvider = Provider((ref) => DiagnosisStorage());

/// 保存された診断結果を読み込む
Future<void> loadSavedDiagnosis(WidgetRef ref) async {
  final storage = ref.read(diagnosisStorageProvider);
  final savedData = await storage.load();
  if (savedData != null) {
    ref.read(yourMbtiProvider.notifier).state = savedData.yourMbti;
    ref.read(partnerMbtiProvider.notifier).state = savedData.partnerMbti;
    ref.read(diagnosisResultProvider.notifier).state = savedData.result;
    ref.read(recentContextProvider.notifier).state = savedData.recentContext;
    ref.read(lineHistoryProvider.notifier).state = savedData.lineHistory;
  }
}

/// 診断結果を保存
Future<void> saveDiagnosis(WidgetRef ref) async {
  final yourMbti = ref.read(yourMbtiProvider);
  final partnerMbti = ref.read(partnerMbtiProvider);
  final result = ref.read(diagnosisResultProvider);
  final recentContext = ref.read(recentContextProvider);
  final lineHistory = ref.read(lineHistoryProvider);

  if (yourMbti != null && partnerMbti != null && result != null) {
    final storage = ref.read(diagnosisStorageProvider);
    await storage.save(
      SavedDiagnosisData(
        yourMbti: yourMbti,
        partnerMbti: partnerMbti,
        result: result,
        recentContext: recentContext,
        lineHistory: lineHistory,
      ),
    );
  }
}

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yourMbti = ref.watch(yourMbtiProvider);
    final partnerMbti = ref.watch(partnerMbtiProvider);
    final lineHistory = ref.watch(lineHistoryProvider);
    final recentContext = ref.watch(recentContextProvider);
    final diagnosisResult = ref.watch(diagnosisResultProvider);
    final isRediagnosisMode = ref.watch(isRediagnosisModeProvider);
    final canSubmit = yourMbti != null && partnerMbti != null;
    final hasDiagnosisResult =
        diagnosisResult != null && yourMbti != null && partnerMbti != null;
    // 診断結果を表示するかどうか（再診断モードでなければ表示）
    final showDiagnosisResult = hasDiagnosisResult && !isRediagnosisMode;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        centerTitle: false,
        // 再診断モードの場合は戻るボタンを表示
        leading:
            isRediagnosisMode
                ? IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.grey.shade800),
                  onPressed: () {
                    // 再診断モードを解除して診断結果に戻る
                    ref.read(isRediagnosisModeProvider.notifier).state = false;
                  },
                )
                : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Strings.homeTitle,
              style: TextStyle(
                fontSize: TextSizes.large,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            if (showDiagnosisResult)
              Text(
                '${yourMbti.emoji} ${yourMbti.name} × ${partnerMbti.emoji} ${partnerMbti.name}',
                style: TextStyle(
                  fontSize: TextSizes.small,
                  color: Colors.grey.shade600,
                ),
              ),
          ],
        ),
        actions:
            showDiagnosisResult
                ? [
                  Padding(
                    padding: EdgeInsets.only(right: Dimens.x16),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // 再診断モードをONにする（診断結果は保持）
                        ref.read(isRediagnosisModeProvider.notifier).state =
                            true;
                      },
                      icon: Icon(
                        Icons.refresh,
                        size: Dimens.x16,
                        color: AppColors.primaryPink,
                      ),
                      label: Text(
                        '再診断',
                        style: TextStyle(
                          fontSize: TextSizes.small,
                          color: AppColors.primaryPink,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.primaryPink),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimens.x20),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimens.x12,
                          vertical: Dimens.x4,
                        ),
                      ),
                    ),
                  ),
                ]
                : null,
      ),
      body:
          showDiagnosisResult
              ? SingleChildScrollView(
                child: Column(
                  children: [
                    DiagnosisResultContent(
                      yourMbti: yourMbti,
                      partnerMbti: partnerMbti,
                      result: diagnosisResult,
                    ),
                    // この診断を活かそうセクション
                    _UseDiagnosisSection(partnerMbti: partnerMbti),
                    SizedBox(height: Dimens.x24),
                  ],
                ),
              )
              : Column(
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
                          // あなたのラブタイプ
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
                                ref.read(yourMbtiProvider.notifier).state =
                                    result;
                              }
                            },
                          ),
                          SizedBox(height: Dimens.x24),

                          // 相手のラブタイプ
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
                                ref.read(partnerMbtiProvider.notifier).state =
                                    result;
                              }
                            },
                          ),
                          SizedBox(height: Dimens.x24),

                          // 最近のできごとセクション
                          _RecentContextSection(
                            onContextChanged: (text) {
                              ref.read(recentContextProvider.notifier).state =
                                  text;
                            },
                          ),
                          SizedBox(height: Dimens.x24),

                          // LINE履歴セクション
                          _LineHistorySection(
                            hasHistory: lineHistory != null,
                            onHistoryChanged: (text) {
                              ref.read(lineHistoryProvider.notifier).state =
                                  text;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  // 脈あり度を見るボタン
                  _SubmitButton(
                    isEnabled: canSubmit,
                    onTap: () async {
                      final result = await Navigator.push<DiagnosisResult>(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => DiagnosisResultScreen(
                                yourMbti: yourMbti!,
                                partnerMbti: partnerMbti!,
                                lineHistory: lineHistory,
                                recentContext: recentContext,
                              ),
                        ),
                      );
                      if (result != null) {
                        ref.read(diagnosisResultProvider.notifier).state =
                            result;
                        // 再診断モードを解除
                        ref.read(isRediagnosisModeProvider.notifier).state =
                            false;
                        // 診断結果を保存
                        await saveDiagnosis(ref);
                      }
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
          Row(
            children: [
              Text(
                Strings.homeLineHistoryTitle,
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimens.x12,
                  vertical: Dimens.x6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryPurple,
                  borderRadius: BorderRadius.circular(Dimens.x8),
                ),
                child: Text(
                  '実装中',
                  style: TextStyle(
                    fontSize: TextSizes.small,
                    fontWeight: FontWeight.w600,
                    color: AppColors.backgroundLight,
                  ),
                ),
              ),
            ],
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

          // 実装中のためぼかし表示
          ClipRRect(
            borderRadius: BorderRadius.circular(Dimens.x12),
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: Dimens.x12),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimens.x12),
                    ),
                  ),
                  child: Text(
                    Strings.homeAddLineHistory,
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // if (false) ...[
          //   // 開いている状態
          //   _UploadButton(
          //     onTap: () {
          //       // TODO: ファイル選択
          //     },
          //   ),
          //   SizedBox(height: Dimens.x16),
          //   Center(
          //     child: Text(
          //       Strings.lineHistoryOr,
          //       style: TextStyle(
          //         fontSize: TextSizes.small,
          //         color: Colors.grey.shade400,
          //       ),
          //     ),
          //   ),
          //   SizedBox(height: Dimens.x16),
          //   Container(
          //     height: 120,
          //     decoration: BoxDecoration(
          //       color: Colors.white,
          //       borderRadius: BorderRadius.circular(Dimens.x16),
          //       border: Border.all(color: Colors.grey.shade200),
          //     ),
          //     child: TextField(
          //       controller: _controller,
          //       maxLines: null,
          //       expands: true,
          //       decoration: InputDecoration(
          //         hintText: Strings.lineHistoryPasteHint,
          //         hintStyle: TextStyle(
          //           fontSize: TextSizes.medium,
          //           color: Colors.grey.shade400,
          //         ),
          //         border: InputBorder.none,
          //         contentPadding: EdgeInsets.all(Dimens.x16),
          //       ),
          //       style: TextStyle(
          //         fontSize: TextSizes.medium,
          //         color: Colors.grey.shade800,
          //       ),
          //       onChanged: (text) {
          //         if (text.trim().isNotEmpty) {
          //           widget.onHistoryChanged(text);
          //         }
          //       },
          //     ),
          //   ),
          //   SizedBox(height: Dimens.x16),
          //   Center(
          //     child: TextButton(
          //       onPressed: () {
          //         setState(() => _isExpanded = false);
          //       },
          //       child: Text(
          //         Strings.lineHistoryCancel,
          //         style: TextStyle(
          //           fontSize: TextSizes.medium,
          //           color: Colors.grey.shade500,
          //         ),
          //       ),
          //     ),
          //   ),
          // ],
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
              borderRadius: BorderRadius.circular(Dimens.x8),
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

/// 最近のできごとセクション
class _RecentContextSection extends StatefulWidget {
  final ValueChanged<String?> onContextChanged;

  const _RecentContextSection({required this.onContextChanged});

  @override
  State<_RecentContextSection> createState() => _RecentContextSectionState();
}

class _RecentContextSectionState extends State<_RecentContextSection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Strings.recentContextTitle,
          style: TextStyle(
            fontSize: TextSizes.medium,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        SizedBox(height: Dimens.x8),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryPink.withValues(alpha: 0.1),
                AppColors.primaryPurple.withValues(alpha: 0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(Dimens.x16),
          ),
          child: Container(
            margin: EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Dimens.x16 - 1),
            ),
            child: TextField(
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: Strings.recentContextHint,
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
                widget.onContextChanged(text.trim().isNotEmpty ? text : null);
              },
            ),
          ),
        ),
        SizedBox(height: Dimens.x8),
        Text(
          Strings.recentContextDescription,
          style: TextStyle(
            fontSize: TextSizes.small,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}

/// この診断を活かそうセクション
class _UseDiagnosisSection extends ConsumerWidget {
  final LoveType partnerMbti;

  const _UseDiagnosisSection({required this.partnerMbti});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: Dimens.cardMargin,
      padding: EdgeInsets.all(Dimens.x12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.cardBorderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ヘッダー
          Row(
            children: [
              Container(
                width: Dimens.x48,
                height: Dimens.x48,
                decoration: BoxDecoration(
                  color: AppColors.primaryPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(Dimens.x12),
                ),
                child: Icon(
                  Icons.edit_outlined,
                  color: AppColors.primaryPink,
                  size: Dimens.x24,
                ),
              ),
              SizedBox(width: Dimens.x16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'この診断を活かそう',
                      style: TextStyle(
                        fontSize: TextSizes.medium,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    SizedBox(height: Dimens.x4),
                    Text(
                      '${partnerMbti.code}タイプに最適なメッセージを作成',
                      style: TextStyle(
                        fontSize: TextSizes.small,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),
          // ボタン
          GestureDetector(
            onTap: () {
              // 添削・提案タブに移動
              ref.read(currentTabProvider.notifier).state = 1;
            },
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: Dimens.x12,
                vertical: Dimens.x16,
              ),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(Dimens.x12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      '添削・提案で最適なメッセージを作る',
                      style: TextStyle(
                        fontSize: TextSizes.medium,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(width: Dimens.x8),
                  Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: Dimens.x20,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: Dimens.x12),
          // 説明文
          Text(
            '診断結果を基に、相手に響くメッセージを提案します',
            style: TextStyle(
              fontSize: TextSizes.small,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
