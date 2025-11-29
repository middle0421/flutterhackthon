import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../correction/presentation/screens/correction_screen.dart';
import '../../../mbti_selection/presentation/providers/mbti_selection_provider.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  static const _primaryPink = Color(0xFFEC407A);
  static const _primaryPurple = Color(0xFF7B1FA2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(selectedLoveTypeProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Dimens.x24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ヘッダー
              Text(
                '恋愛コンサルティング',
                style: TextStyle(
                  fontSize: TextSizes.extraLarge,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              SizedBox(height: Dimens.x4),
              Text(
                'あなたの恋を応援します',
                style: TextStyle(
                  fontSize: TextSizes.small,
                  color: Colors.grey.shade500,
                ),
              ),
              SizedBox(height: Dimens.x24),

              // 相手の恋愛タイプカード
              _GradientCard(
                gradient: const LinearGradient(
                  colors: [_primaryPink, _primaryPurple],
                ),
                icon: Icons.favorite,
                title: '相手の恋愛タイプ',
                subtitle: selectedType?.code ?? '未設定',
                onTap: () {
                  // TODO: タイプ選択画面へ
                },
              ),
              SizedBox(height: Dimens.x16),

              // 脈あり診断カード
              _GradientCard(
                gradient: const LinearGradient(
                  colors: [_primaryPink, Color(0xFFE91E63)],
                ),
                icon: Icons.chat_bubble,
                title: '脈あり診断',
                subtitle: 'LINE履歴を分析する',
                onTap: () {
                  // TODO: 脈あり診断画面へ
                },
              ),
              SizedBox(height: Dimens.x16),

              // 返信をAI添削カード
              _WhiteCard(
                icon: Icons.edit,
                iconColor: _primaryPurple,
                title: '返信をAI添削',
                subtitle: 'より良い印象に改善',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CorrectionScreen(showBackButton: true),
                    ),
                  );
                },
              ),
              SizedBox(height: Dimens.x16),

              // AIに返事案を作ってもらうカード
              _WhiteCard(
                icon: Icons.auto_awesome,
                iconColor: _primaryPink,
                title: 'AIに返事案を作ってもらう',
                subtitle: '最適な返信を提案',
                onTap: () {
                  // TODO: 提案画面へ
                },
              ),
              SizedBox(height: Dimens.x32),

              // 恋愛タイプ別アドバイス
              Text(
                '恋愛タイプ別アドバイス',
                style: TextStyle(
                  fontSize: TextSizes.large,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              SizedBox(height: Dimens.x16),

              // 2列カード
              Row(
                children: [
                  Expanded(
                    child: _SmallGradientCard(
                      gradient: const LinearGradient(
                        colors: [_primaryPink, Color(0xFFE91E63)],
                      ),
                      icon: Icons.card_giftcard,
                      title: 'デートの誘い方',
                      onTap: () {},
                    ),
                  ),
                  SizedBox(width: Dimens.x16),
                  Expanded(
                    child: _SmallGradientCard(
                      gradient: const LinearGradient(
                        colors: [_primaryPurple, Color(0xFF9C27B0)],
                      ),
                      icon: Icons.chat,
                      title: '会話のコツ',
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientCard extends StatelessWidget {
  final Gradient gradient;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _GradientCard({
    required this.gradient,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(Dimens.x24),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(Dimens.x16),
        ),
        child: Row(
          children: [
            Container(
              width: Dimens.x64,
              height: Dimens.x64,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(Dimens.x16),
              ),
              child: Icon(icon, color: Colors.white, size: Dimens.x32),
            ),
            SizedBox(width: Dimens.x16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: TextSizes.small,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  SizedBox(height: Dimens.x4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: TextSizes.large,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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

class _WhiteCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _WhiteCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(Dimens.x16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Dimens.x16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: Dimens.x50,
              height: Dimens.x50,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(Dimens.x12),
              ),
              child: Icon(icon, color: iconColor, size: Dimens.x24),
            ),
            SizedBox(width: Dimens.x16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: Dimens.x2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: TextSizes.extraSmall,
                      color: Colors.grey.shade500,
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

class _SmallGradientCard extends StatelessWidget {
  final Gradient gradient;
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SmallGradientCard({
    required this.gradient,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(Dimens.x16),
        height: 120,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(Dimens.x16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: Dimens.x32),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
