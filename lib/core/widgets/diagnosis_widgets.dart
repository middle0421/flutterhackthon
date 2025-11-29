import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/dimens.dart';
import '../constants/text_sizes.dart';
import '../../features/mbti_selection/domain/models/mbti_type.dart';
import '../../features/home/domain/models/diagnosis_result.dart';

/// ローディング画面（ドクンドクンハート）
class DiagnosisLoading extends StatefulWidget {
  const DiagnosisLoading({super.key});

  @override
  State<DiagnosisLoading> createState() => _DiagnosisLoadingState();
}

class _DiagnosisLoadingState extends State<DiagnosisLoading>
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

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFCE4EC), Color(0xFFF3E5F5)],
        ),
      ),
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
    );
  }
}

/// 結果コンテンツ（スコア + 相性ポイント）
class DiagnosisResultContent extends StatelessWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;
  final DiagnosisResult result;

  const DiagnosisResultContent({
    super.key,
    required this.yourMbti,
    required this.partnerMbti,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          DiagnosisScoreCard(
            yourMbti: yourMbti,
            partnerMbti: partnerMbti,
            score: result.compatibilityScore,
            title: result.compatibilityTitle,
          ),
          DiagnosisCompatibilityCard(
            compatibilityPoints: result.compatibilityPoints,
          ),
          SizedBox(height: Dimens.x16),
          DiagnosisApproachCard(approaches: result.approaches),
          SizedBox(height: Dimens.x16),
          if (result.summary.isNotEmpty)
            DiagnosisSummaryCard(summary: result.summary),
          SizedBox(height: Dimens.x24),
        ],
      ),
    );
  }
}

/// スコアカード
class DiagnosisScoreCard extends StatelessWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;
  final int score;
  final String title;

  const DiagnosisScoreCard({
    super.key,
    required this.yourMbti,
    required this.partnerMbti,
    required this.score,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: Dimens.x16,
        vertical: Dimens.x24,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.x8,
        vertical: Dimens.x24,
      ),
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
            children: [
              Expanded(child: _TypeCard(type: yourMbti, label: 'あなた')),
              Container(
                width: Dimens.x40,
                height: Dimens.x40,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: Dimens.x24,
                ),
              ),
              Expanded(child: _TypeCard(type: partnerMbti, label: '相手')),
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
              '$score%',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: Dimens.x8),
          Text(
            title,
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

class _TypeCard extends StatelessWidget {
  final LoveType type;
  final String label;

  const _TypeCard({required this.type, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Dimens.x2),
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.x4,
        vertical: Dimens.x16,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryPink.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(Dimens.x12),
      ),
      child: Column(
        children: [
          Text(type.emoji, style: TextStyle(fontSize: 32)),
          SizedBox(height: Dimens.x8),
          Text(
            type.name,
            style: TextStyle(
              fontSize: TextSizes.medium,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Dimens.x4),
          Text(
            type.code,
            style: TextStyle(
              fontSize: TextSizes.small,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryPink,
            ),
          ),
          SizedBox(height: Dimens.x8),
          Text(
            label,
            style: TextStyle(
              fontSize: TextSizes.small,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

/// 相性ポイントカード
class DiagnosisCompatibilityCard extends StatelessWidget {
  final List<String> compatibilityPoints;

  const DiagnosisCompatibilityCard({
    super.key,
    required this.compatibilityPoints,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Dimens.x16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: AppColors.primaryPurple,
                size: Dimens.x24,
              ),
              SizedBox(width: Dimens.x8),
              Text(
                '相性のポイント',
                style: TextStyle(
                  fontSize: TextSizes.large,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),
          ...compatibilityPoints.map(
            (point) => Padding(
              padding: EdgeInsets.only(bottom: Dimens.x8),
              child: _TraitItem(text: point),
            ),
          ),
        ],
      ),
    );
  }
}

class _TraitItem extends StatelessWidget {
  final String text;

  const _TraitItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: Dimens.x16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '•',
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(width: Dimens.x8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: TextSizes.medium,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// おすすめアプローチカード
class DiagnosisApproachCard extends StatelessWidget {
  final List<DiagnosisApproach> approaches;

  const DiagnosisApproachCard({super.key, required this.approaches});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Dimens.x16),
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
                'おすすめアプローチ',
                style: TextStyle(
                  fontSize: TextSizes.large,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),
          ...approaches.asMap().entries.map(
            (entry) => Padding(
              padding: EdgeInsets.only(
                bottom: entry.key < approaches.length - 1 ? Dimens.x12 : 0,
              ),
              child: _ApproachItem(
                number: entry.key + 1,
                title: entry.value.title,
                description: entry.value.description,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApproachItem extends StatelessWidget {
  final int number;
  final String title;
  final String description;

  const _ApproachItem({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.x16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(Dimens.x12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: Dimens.x28,
            height: Dimens.x28,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: Dimens.x12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: Dimens.x4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: TextSizes.small,
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// サマリーカード
class DiagnosisSummaryCard extends StatelessWidget {
  final String summary;

  const DiagnosisSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Dimens.x16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.favorite,
                color: AppColors.primaryPink,
                size: Dimens.x24,
              ),
              SizedBox(width: Dimens.x8),
              Text(
                'まとめ',
                style: TextStyle(
                  fontSize: TextSizes.large,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),
          Text(
            summary,
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.grey.shade700,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
