import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../mbti_selection/domain/models/mbti_type.dart';

class DiagnosisResultScreen extends StatefulWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;
  final String? lineHistory;

  const DiagnosisResultScreen({
    super.key,
    required this.yourMbti,
    required this.partnerMbti,
    this.lineHistory,
  });

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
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

    // 2秒後に結果を表示
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _controller.stop();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _LoadingView(scaleAnimation: _scaleAnimation);
    }
    return _ResultView(
      yourMbti: widget.yourMbti,
      partnerMbti: widget.partnerMbti,
    );
  }
}

class _LoadingView extends StatelessWidget {
  final Animation<double> scaleAnimation;

  const _LoadingView({required this.scaleAnimation});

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
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ハートアニメーション（ドクンドクン）
                AnimatedBuilder(
                  animation: scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: scaleAnimation.value,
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
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;

  const _ResultView({
    required this.yourMbti,
    required this.partnerMbti,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '診断結果',
          style: TextStyle(
            fontSize: TextSizes.large,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // スコアカード
            _ScoreCard(yourMbti: yourMbti, partnerMbti: partnerMbti),
            // 相性分析
            _CompatibilityCard(yourMbti: yourMbti, partnerMbti: partnerMbti),
            SizedBox(height: Dimens.x24),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(Dimens.x24),
          child: SizedBox(
            width: double.infinity,
            height: Dimens.x56,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimens.x32),
                ),
                elevation: 0,
              ),
              child: Text(
                '閉じる',
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;

  const _ScoreCard({
    required this.yourMbti,
    required this.partnerMbti,
  });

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
            shaderCallback: (bounds) =>
                AppColors.primaryGradient.createShader(bounds),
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

  const _TypeBadge({
    required this.type,
    required this.label,
  });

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

  const _CompatibilityCard({
    required this.yourMbti,
    required this.partnerMbti,
  });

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

  const _AdviceItem({
    required this.icon,
    required this.text,
  });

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
