import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../home/presentation/screens/home_tab.dart';
import '../../../mbti_selection/domain/models/mbti_type.dart';

class MbtiOnboardingFlow extends ConsumerStatefulWidget {
  final VoidCallback onComplete;

  const MbtiOnboardingFlow({super.key, required this.onComplete});

  @override
  ConsumerState<MbtiOnboardingFlow> createState() => _MbtiOnboardingFlowState();
}

class _MbtiOnboardingFlowState extends ConsumerState<MbtiOnboardingFlow> {
  int _currentStep = 0;
  LoveType? _yourMbti;
  LoveType? _partnerMbti;

  String get _title => _currentStep == 0 ? Strings.homeYourMbti : Strings.homePartnerMbti;
  String get _subtitle => _currentStep == 0
      ? 'まずはあなたの恋愛タイプを選んでください'
      : '次に相手の恋愛タイプを選んでください';

  LoveType? get _currentSelection => _currentStep == 0 ? _yourMbti : _partnerMbti;

  void _onTypeSelected(LoveType type) {
    setState(() {
      if (_currentStep == 0) {
        _yourMbti = type;
      } else {
        _partnerMbti = type;
      }
    });
  }

  void _onNext() {
    if (_currentStep == 0 && _yourMbti != null) {
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1 && _partnerMbti != null) {
      // 両方の選択を保存
      ref.read(yourMbtiProvider.notifier).state = _yourMbti;
      ref.read(partnerMbtiProvider.notifier).state = _partnerMbti;
      widget.onComplete();
    }
  }

  void _onBack() {
    if (_currentStep == 1) {
      setState(() => _currentStep = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        elevation: 0,
        leading: _currentStep == 1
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
            colors: [
              Color(0xFFFCE4EC),
              Color(0xFFF3E5F5),
            ],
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
                _StepIndicator(currentStep: _currentStep),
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
                // グリッド
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.9,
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
                // 選択中のタイプ説明
                if (_currentSelection != null) ...[
                  SizedBox(height: Dimens.x16),
                  _DescriptionCard(type: _currentSelection!),
                ],
                SizedBox(height: Dimens.x16),
                // 次へボタン
                SizedBox(
                  width: double.infinity,
                  height: Dimens.x50,
                  child: ElevatedButton(
                    onPressed: _currentSelection != null ? _onNext : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentSelection != null
                          ? AppColors.primaryPink
                          : Colors.grey.shade300,
                      foregroundColor: _currentSelection != null
                          ? Colors.white
                          : Colors.grey.shade500,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimens.x32),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _currentStep == 0 ? '次へ' : '診断を始める',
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

class _StepIndicator extends StatelessWidget {
  final int currentStep;

  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StepDot(isActive: true, label: '1'),
        Expanded(
          child: Container(
            height: 2,
            color: currentStep >= 1 ? AppColors.primaryPink : Colors.grey.shade300,
          ),
        ),
        _StepDot(isActive: currentStep >= 1, label: '2'),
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
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Dimens.x16),
              border: isSelected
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
            child: Center(
              child: Text(
                type.code,
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.primaryPink : Colors.grey.shade700,
                ),
              ),
            ),
          ),
          if (isSelected)
            Positioned(
              top: -8,
              right: -8,
              child: Container(
                width: Dimens.x24,
                height: Dimens.x24,
                decoration: const BoxDecoration(
                  color: AppColors.primaryPink,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, size: Dimens.x16, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  final LoveType type;

  const _DescriptionCard({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Dimens.x16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            type.code,
            style: TextStyle(
              fontSize: TextSizes.large,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          SizedBox(height: Dimens.x4),
          Text(
            '${type.name} - ${type.description}',
            style: TextStyle(
              fontSize: TextSizes.small,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
