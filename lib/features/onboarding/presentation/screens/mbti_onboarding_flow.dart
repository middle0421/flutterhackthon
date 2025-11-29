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
  int _currentStep = 0; // 0: あなた, 1: 相手, 2: ローディング, 3: 結果
  LoveType? _yourMbti;
  LoveType? _partnerMbti;

  String get _title {
    switch (_currentStep) {
      case 0:
        return Strings.homeYourMbti;
      case 1:
        return Strings.homePartnerMbti;
      case 2:
        return '診断中...';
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

  void _onNext() async {
    if (_currentStep == 0 && _yourMbti != null) {
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1 && _partnerMbti != null) {
      // 両方の選択を保存
      ref.read(yourMbtiProvider.notifier).state = _yourMbti;
      ref.read(partnerMbtiProvider.notifier).state = _partnerMbti;
      // ローディング画面へ
      setState(() => _currentStep = 2);
      // 2秒後に結果画面へ
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _currentStep = 3);
      }
    }
  }

  void _onBack() {
    if (_currentStep == 1) {
      setState(() => _currentStep = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ステップ3: ローディング画面
    if (_currentStep == 2) {
      return _LoadingStep();
    }

    // ステップ4: 結果画面
    if (_currentStep == 3) {
      return _ResultStep(
        yourMbti: _yourMbti!,
        partnerMbti: _partnerMbti!,
        onComplete: widget.onComplete,
      );
    }

    // ステップ1, 2: MBTI選択
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        elevation: 0,
        leading:
            _currentStep == 1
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
                _StepIndicator(currentStep: _currentStep, totalSteps: 3),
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
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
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
                      _currentStep == 0 ? '次へ' : '診断を見る',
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
  final int totalSteps;

  const _StepIndicator({required this.currentStep, this.totalSteps = 3});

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
            child: Center(
              child: Text(
                type.code,
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.w600,
                  color:
                      isSelected ? AppColors.primaryPink : Colors.grey.shade700,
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

// ローディング画面
class _LoadingStep extends StatefulWidget {
  @override
  State<_LoadingStep> createState() => _LoadingStepState();
}

class _LoadingStepState extends State<_LoadingStep>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFCE4EC), Color(0xFFF3E5F5)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(Dimens.x24),
                child: _StepIndicator(currentStep: 2, totalSteps: 3),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ハートアニメーション（ドクンドクン）
                      AnimatedBuilder(
                        animation: _scaleAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scaleAnimation.value,
                            child: child,
                          );
                        },
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.primaryPink.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.favorite,
                            size: 50,
                            color: AppColors.primaryPink,
                          ),
                        ),
                      ),
                      SizedBox(height: Dimens.x32),
                      Text(
                        '相性を診断中...',
                        style: TextStyle(
                          fontSize: TextSizes.large,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      SizedBox(height: Dimens.x8),
                      Text(
                        'お二人の相性を分析しています',
                        style: TextStyle(
                          fontSize: TextSizes.medium,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: Dimens.x32),
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryPink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 結果画面
class _ResultStep extends StatelessWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;
  final VoidCallback onComplete;

  const _ResultStep({
    required this.yourMbti,
    required this.partnerMbti,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // ステップインジケーター
            Padding(
              padding: EdgeInsets.all(Dimens.x24),
              child: _StepIndicator(currentStep: 2, totalSteps: 3),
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
            // コンテンツ
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // スコアカード
                    _ScoreCard(yourMbti: yourMbti, partnerMbti: partnerMbti),
                    // 相性分析
                    _CompatibilityCard(
                      yourMbti: yourMbti,
                      partnerMbti: partnerMbti,
                    ),
                    SizedBox(height: Dimens.x24),
                  ],
                ),
              ),
            ),
            // はじめるボタン
            Padding(
              padding: EdgeInsets.all(Dimens.x24),
              child: SizedBox(
                width: double.infinity,
                height: Dimens.x56,
                child: ElevatedButton(
                  onPressed: onComplete,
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

class _ScoreCard extends StatelessWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;

  const _ScoreCard({required this.yourMbti, required this.partnerMbti});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(Dimens.x24),
      padding: EdgeInsets.all(Dimens.x24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 二人のタイプ表示
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TypeBadge(type: yourMbti, label: 'あなた'),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Dimens.x16),
                child: Icon(
                  Icons.favorite,
                  color: AppColors.primaryPink,
                  size: Dimens.x32,
                ),
              ),
              _TypeBadge(type: partnerMbti, label: '相手'),
            ],
          ),
          SizedBox(height: Dimens.x24),

          // 相性スコア
          Text(
            '相性度',
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: Dimens.x8),
          ShaderMask(
            shaderCallback:
                (bounds) => AppColors.primaryGradient.createShader(bounds),
            child: Text(
              '78%',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: Dimens.x8),
          Text(
            '相性バツグン!',
            style: TextStyle(
              fontSize: TextSizes.medium,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryPink,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final LoveType type;
  final String label;

  const _TypeBadge({required this.type, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Dimens.x16,
            vertical: Dimens.x8,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryPink.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(Dimens.x12),
          ),
          child: Text(
            type.code,
            style: TextStyle(
              fontSize: TextSizes.large,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryPink,
            ),
          ),
        ),
        SizedBox(height: Dimens.x4),
        Text(
          label,
          style: TextStyle(
            fontSize: TextSizes.small,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _CompatibilityCard extends StatelessWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;

  const _CompatibilityCard({required this.yourMbti, required this.partnerMbti});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Dimens.x24),
      padding: EdgeInsets.all(Dimens.x24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(Dimens.x16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.white, size: Dimens.x24),
              SizedBox(width: Dimens.x8),
              Text(
                '相性のポイント',
                style: TextStyle(
                  fontSize: TextSizes.large,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),
          _AdviceItem(
            icon: Icons.thumb_up,
            text: '${yourMbti.name}と${partnerMbti.name}は、お互いの個性を尊重できる関係です',
          ),
          SizedBox(height: Dimens.x12),
          _AdviceItem(
            icon: Icons.chat_bubble,
            text: 'コミュニケーションを大切にすると、さらに関係が深まります',
          ),
          SizedBox(height: Dimens.x12),
          _AdviceItem(
            icon: Icons.favorite,
            text: '素直な気持ちを伝えることで、相手も心を開いてくれるでしょう',
          ),
        ],
      ),
    );
  }
}

class _AdviceItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _AdviceItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.white.withValues(alpha: 0.8),
          size: Dimens.x20,
        ),
        SizedBox(width: Dimens.x12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
