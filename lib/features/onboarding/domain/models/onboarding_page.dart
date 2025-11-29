import 'package:flutter/material.dart';

class OnboardingPage {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;

  const OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
  });
}

const onboardingPages = [
  OnboardingPage(
    title: '恋の悩み、AIがサポート',
    subtitle: 'あなたの恋愛を成功に導くパーソナルコンサルタント',
    icon: Icons.favorite,
    gradientColors: [Color(0xFFE91E63), Color(0xFFAD1457)],
  ),
  OnboardingPage(
    title: '24時間いつでも相談',
    subtitle: '深夜でも早朝でも、あなたの味方がここにいます',
    icon: Icons.access_time_filled,
    gradientColors: [Color(0xFF9C27B0), Color(0xFF6A1B9A)],
  ),
  OnboardingPage(
    title: 'プライバシーを守る',
    subtitle: '誰にも言えない悩みも安心して話せます',
    icon: Icons.lock,
    gradientColors: [Color(0xFF673AB7), Color(0xFF4527A0)],
  ),
];
