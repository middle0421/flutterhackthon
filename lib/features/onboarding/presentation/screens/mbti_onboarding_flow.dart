import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../../core/widgets/diagnosis_widgets.dart';
import '../../../home/data/diagnosis_repository.dart';
import '../../../home/domain/models/diagnosis_result.dart';
import '../../../home/presentation/screens/home_tab.dart';
import '../../../mbti_selection/domain/models/mbti_type.dart';

class MbtiOnboardingFlow extends ConsumerStatefulWidget {
  final VoidCallback onComplete;

  const MbtiOnboardingFlow({super.key, required this.onComplete});

  @override
  ConsumerState<MbtiOnboardingFlow> createState() => _MbtiOnboardingFlowState();
}

class _MbtiOnboardingFlowState extends ConsumerState<MbtiOnboardingFlow> {
  int _currentStep = 0; // 0: あなた, 1: 相手, 2: 出来事・LINE, 3: 結果
  LoveType? _yourMbti;
  LoveType? _partnerMbti;
  String? _recentContext;
  String? _lineHistory;

  String get _title {
    switch (_currentStep) {
      case 0:
        return Strings.homeYourMbti;
      case 1:
        return Strings.homePartnerMbti;
      case 2:
        return '追加情報（任意）';
      default:
        return '診断結果';
    }
  }

  String get _subtitle {
    switch (_currentStep) {
      case 0:
        return 'まずはあなたの恋愛タイプを選んでください';
      case 1:
        return '次に相手の恋愛タイプを選んでください';
      case 2:
        return '入力すると、より精度の高い診断ができます';
      default:
        return '';
    }
  }

  LoveType? get _currentSelection =>
      _currentStep == 0 ? _yourMbti : _partnerMbti;

  void _onTypeSelected(LoveType type) {
    setState(() {
      if (_currentStep == 0) {
        _yourMbti = type;
      } else if (_currentStep == 1) {
        _partnerMbti = type;
      }
    });
  }

  void _onNext() {
    if (_currentStep == 0 && _yourMbti != null) {
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1 && _partnerMbti != null) {
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      // 両方の選択を保存
      ref.read(yourMbtiProvider.notifier).state = _yourMbti;
      ref.read(partnerMbtiProvider.notifier).state = _partnerMbti;
      // 結果画面へ（_ResultStep 内でローディング表示）
      setState(() => _currentStep = 3);
    }
  }

  void _onBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ステップ3: 結果画面（ローディング → 結果表示）
    if (_currentStep == 3) {
      return _ResultStep(
        yourMbti: _yourMbti!,
        partnerMbti: _partnerMbti!,
        recentContext: _recentContext,
        lineHistory: _lineHistory,
        onComplete: widget.onComplete,
      );
    }

    // ステップ2: 出来事・LINE入力
    if (_currentStep == 2) {
      return _ContextInputStep(
        recentContext: _recentContext,
        lineHistory: _lineHistory,
        onRecentContextChanged:
            (value) => setState(() => _recentContext = value),
        onLineHistoryChanged: (value) => setState(() => _lineHistory = value),
        onNext: _onNext,
        onBack: _onBack,
      );
    }

    // ステップ0, 1: MBTI選択
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        elevation: 0,
        leading:
            _currentStep > 0
                ? IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: _onBack,
                )
                : null,
        title: Text(
          _title,
          style: TextStyle(
            fontSize: TextSizes.large,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFCE4EC), Color(0xFFF3E5F5)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimens.x24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: Dimens.x16),
                // ステップインジケーター
                _StepIndicator(currentStep: _currentStep, totalSteps: 4),
                SizedBox(height: Dimens.x16),
                // サブタイトル
                Text(
                  _subtitle,
                  style: TextStyle(
                    fontSize: TextSizes.small,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: Dimens.x24),
                // グリッド（2列）
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.3,
                        ),
                    itemCount: loveTypes.length,
                    itemBuilder: (context, index) {
                      final type = loveTypes[index];
                      final isSelected = _currentSelection?.code == type.code;
                      return _LoveTypeCard(
                        type: type,
                        isSelected: isSelected,
                        onTap: () => _onTypeSelected(type),
                      );
                    },
                  ),
                ),
                SizedBox(height: Dimens.x16),
                // 次へボタン
                SizedBox(
                  width: double.infinity,
                  height: Dimens.x50,
                  child: ElevatedButton(
                    onPressed: _currentSelection != null ? _onNext : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _currentSelection != null
                              ? AppColors.primaryPink
                              : Colors.grey.shade300,
                      foregroundColor:
                          _currentSelection != null
                              ? Colors.white
                              : Colors.grey.shade500,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimens.x32),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      '次へ',
                      style: TextStyle(
                        fontSize: TextSizes.medium,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Dimens.x32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ステップ2: 出来事・LINE履歴入力
class _ContextInputStep extends StatelessWidget {
  final String? recentContext;
  final String? lineHistory;
  final ValueChanged<String?> onRecentContextChanged;
  final ValueChanged<String?> onLineHistoryChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const _ContextInputStep({
    required this.recentContext,
    required this.lineHistory,
    required this.onRecentContextChanged,
    required this.onLineHistoryChanged,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: onBack,
        ),
        title: Text(
          '追加情報（任意）',
          style: TextStyle(
            fontSize: TextSizes.large,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFCE4EC), Color(0xFFF3E5F5)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimens.x24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: Dimens.x16),
                  // ステップインジケーター
                  _StepIndicator(currentStep: 2, totalSteps: 4),
                SizedBox(height: Dimens.x16),
                Text(
                  '入力すると、より精度の高い診断ができます',
                  style: TextStyle(
                    fontSize: TextSizes.small,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: Dimens.x24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 最近の出来事
                        Text(
                          Strings.recentContextTitle,
                          style: TextStyle(
                            fontSize: TextSizes.medium,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        SizedBox(height: Dimens.x8),
                        Text(
                          Strings.recentContextDescription,
                          style: TextStyle(
                            fontSize: TextSizes.small,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: Dimens.x12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(Dimens.x12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: Strings.recentContextHint,
                              hintStyle: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: TextSizes.small,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(Dimens.x16),
                            ),
                            onChanged:
                                (value) => onRecentContextChanged(
                                  value.isEmpty ? null : value,
                                ),
                          ),
                        ),
                        SizedBox(height: Dimens.x24),
                        // LINE履歴（実装中）
                        Row(
                          children: [
                            Text(
                              'LINE履歴で精度アップ（任意）',
                              style: TextStyle(
                                fontSize: TextSizes.medium,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade800,
                              ),
                            ),
                            SizedBox(width: Dimens.x8),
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
                        SizedBox(height: Dimens.x8),
                        Text(
                          '履歴を入れると、より詳しい脈あり度が分かります',
                          style: TextStyle(
                            fontSize: TextSizes.small,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: Dimens.x12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(Dimens.x12),
                          child: ImageFiltered(
                            imageFilter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(Dimens.x16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(Dimens.x12),
                                border: Border.all(
                                  color: AppColors.primaryPurple.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Column(
                                children: [
                                  SizedBox(height: Dimens.x24),
                                  Text(
                                    '+ LINE履歴を追加する',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: TextSizes.medium,
                                    ),
                                  ),
                                  SizedBox(height: Dimens.x24),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: Dimens.x16),
                // 診断ボタン
                SizedBox(
                  width: double.infinity,
                  height: Dimens.x50,
                  child: ElevatedButton(
                    onPressed: onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPink,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimens.x32),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      '診断を見る',
                      style: TextStyle(
                        fontSize: TextSizes.medium,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Dimens.x8),
                // スキップボタン
                SizedBox(
                  width: double.infinity,
                  height: Dimens.x50,
                  child: TextButton(
                    onPressed: onNext,
                    child: Text(
                      'スキップして診断',
                      style: TextStyle(
                        fontSize: TextSizes.medium,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Dimens.x16),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const _StepIndicator({required this.currentStep, this.totalSteps = 4});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StepDot(isActive: true, label: '1'),
        Expanded(
          child: Container(
            height: 2,
            color:
                currentStep >= 1 ? AppColors.primaryPink : Colors.grey.shade300,
          ),
        ),
        _StepDot(isActive: currentStep >= 1, label: '2'),
        Expanded(
          child: Container(
            height: 2,
            color:
                currentStep >= 2 ? AppColors.primaryPink : Colors.grey.shade300,
          ),
        ),
        _StepDot(isActive: currentStep >= 2, label: '3'),
        Expanded(
          child: Container(
            height: 2,
            color:
                currentStep >= 3 ? AppColors.primaryPink : Colors.grey.shade300,
          ),
        ),
        _StepDot(isActive: currentStep >= 3, label: '4'),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final bool isActive;
  final String label;

  const _StepDot({required this.isActive, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Dimens.x32,
      height: Dimens.x32,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryPink : Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: TextSizes.small,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : Colors.grey.shade500,
          ),
        ),
      ),
    );
  }
}

class _LoveTypeCard extends StatelessWidget {
  final LoveType type;
  final bool isSelected;
  final VoidCallback onTap;

  const _LoveTypeCard({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Dimens.x16),
          border:
              isSelected
                  ? Border.all(color: AppColors.primaryPink, width: 2)
                  : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 絵文字
            Text(type.emoji, style: const TextStyle(fontSize: 32)),
            SizedBox(height: Dimens.x8),
            // 名前
            Text(
              type.name,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Dimens.x4),
            // コード
            Text(
              type.code,
              style: TextStyle(
                fontSize: TextSizes.small,
                color:
                    isSelected ? AppColors.primaryPink : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 結果画面
class _ResultStep extends ConsumerStatefulWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;
  final String? recentContext;
  final String? lineHistory;
  final VoidCallback onComplete;

  const _ResultStep({
    required this.yourMbti,
    required this.partnerMbti,
    this.recentContext,
    this.lineHistory,
    required this.onComplete,
  });

  @override
  ConsumerState<_ResultStep> createState() => _ResultStepState();
}

class _ResultStepState extends ConsumerState<_ResultStep> {
  final _repository = DiagnosisRepository();
  bool _isLoading = true;
  DiagnosisResult? _result;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDiagnosis();
  }

  Future<void> _loadDiagnosis() async {
    try {
      final result = await _repository.getDiagnosis(
        yourTypeCode: widget.yourMbti.code,
        partnerTypeCode: widget.partnerMbti.code,
        recentContext: widget.recentContext,
        lineHistory: widget.lineHistory,
      );
      if (mounted) {
        setState(() {
          _result = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _onComplete() async {
    // Provider に結果を保存
    ref.read(yourMbtiProvider.notifier).state = widget.yourMbti;
    ref.read(partnerMbtiProvider.notifier).state = widget.partnerMbti;
    ref.read(diagnosisResultProvider.notifier).state = _result;
    ref.read(recentContextProvider.notifier).state = widget.recentContext;
    ref.read(lineHistoryProvider.notifier).state = widget.lineHistory;
    // 永続化
    await saveDiagnosis(ref);
    // 完了コールバック
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: SafeArea(child: DiagnosisLoading()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundLight,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(Dimens.x24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  SizedBox(height: Dimens.x16),
                  Text(
                    '診断に失敗しました',
                    style: TextStyle(
                      fontSize: TextSizes.large,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: Dimens.x8),
                  Text(
                    _errorMessage!,
                    style: TextStyle(
                      fontSize: TextSizes.small,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: Dimens.x24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _errorMessage = null;
                      });
                      _loadDiagnosis();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPink,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('再試行'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // ステップインジケーター
            Padding(
              padding: EdgeInsets.all(Dimens.x24),
              child: _StepIndicator(currentStep: 3, totalSteps: 4),
            ),
            // タイトル
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimens.x24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '診断結果',
                  style: TextStyle(
                    fontSize: TextSizes.large,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ),
            SizedBox(height: Dimens.x8),
            // コンテンツ（共通ウィジェット）
            Expanded(
              child: DiagnosisResultContent(
                yourMbti: widget.yourMbti,
                partnerMbti: widget.partnerMbti,
                result: _result!,
              ),
            ),
            // はじめるボタン
            Padding(
              padding: EdgeInsets.all(Dimens.x24),
              child: SizedBox(
                width: double.infinity,
                height: Dimens.x56,
                child: ElevatedButton(
                  onPressed: _onComplete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimens.x32),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'はじめる',
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
