import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../correction/presentation/screens/correction_screen.dart';

class AiAssistSelectionScreen extends ConsumerWidget {
  const AiAssistSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(Dimens.x24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Strings.aiAssistTitle,
                style: TextStyle(
                  fontSize: TextSizes.extraLarge,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              SizedBox(height: Dimens.x4),
              Text(
                Strings.aiAssistSubtitle,
                style: TextStyle(
                  fontSize: TextSizes.small,
                  color: Colors.grey.shade500,
                ),
              ),
              SizedBox(height: Dimens.x32),

              // 返信の添削カード
              _SelectionCard(
                gradient: AppColors.pinkGradient,
                icon: Icons.edit,
                title: Strings.aiAssistCorrectionTitle,
                subtitle: Strings.aiAssistCorrectionSubtitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CorrectionScreen(showBackButton: true),
                    ),
                  );
                },
              ),
              SizedBox(height: Dimens.x16),

              // 返信の提案カード
              _SelectionCard(
                gradient: AppColors.purpleGradient,
                icon: Icons.lightbulb_outline,
                title: Strings.aiAssistSuggestionTitle,
                subtitle: Strings.aiAssistSuggestionSubtitle,
                onTap: () {
                  // TODO: 提案画面へ
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionCard extends StatelessWidget {
  final Gradient gradient;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SelectionCard({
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(Dimens.x16),
          boxShadow: AppDecorations.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: Dimens.x64,
              height: Dimens.x64,
              decoration: BoxDecoration(
                gradient: gradient,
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
                      fontSize: TextSizes.large,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: Dimens.x4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: TextSizes.small,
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
