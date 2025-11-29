import 'package:flutter/material.dart';
import '../../../../core/constants/strings.dart';

class OnboardingPage {
  final String title;
  final String subtitle;
  final IconData mainIcon;
  final IconData subIcon;
  final List<Color> gradientColors;

  const OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.mainIcon,
    required this.subIcon,
    required this.gradientColors,
  });
}

final onboardingPages = [
  OnboardingPage(
    title: Strings.onboarding1Title,
    subtitle: Strings.onboarding1Subtitle,
    mainIcon: Icons.favorite,
    subIcon: Icons.chat_bubble,
    gradientColors: const [Color(0xFFEC407A), Color(0xFF7B1FA2)],
  ),
  OnboardingPage(
    title: Strings.onboarding2Title,
    subtitle: Strings.onboarding2Subtitle,
    mainIcon: Icons.trending_up,
    subIcon: Icons.favorite,
    gradientColors: const [Color(0xFFEC407A), Color(0xFF7B1FA2)],
  ),
  OnboardingPage(
    title: Strings.onboarding3Title,
    subtitle: Strings.onboarding3Subtitle,
    mainIcon: Icons.edit,
    subIcon: Icons.chat_bubble,
    gradientColors: const [Color(0xFFEC407A), Color(0xFF7B1FA2)],
  ),
];
