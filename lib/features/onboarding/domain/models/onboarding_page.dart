import 'package:flutter/material.dart';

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

const onboardingPages = [
  OnboardingPage(
    title: '恋の悩み、AIがサポート',
    subtitle: 'あなたの恋愛を成功に導くパーソナルコンサルタント',
    mainIcon: Icons.favorite,
    subIcon: Icons.chat_bubble,
    gradientColors: [Color(0xFFEC407A), Color(0xFF7B1FA2)],
  ),
  OnboardingPage(
    title: '脈あり診断',
    subtitle: 'LINE履歴から好意を分析。相手の気持ちを可視化します。',
    mainIcon: Icons.trending_up,
    subIcon: Icons.favorite,
    gradientColors: [Color(0xFFEC407A), Color(0xFF7B1FA2)],
  ),
  OnboardingPage(
    title: 'AI添削・AI提案',
    subtitle: '良い返事例や改善点を教えてくれる。恋愛成功率アップ。',
    mainIcon: Icons.edit,
    subIcon: Icons.chat_bubble,
    gradientColors: [Color(0xFFEC407A), Color(0xFF7B1FA2)],
  ),
];
