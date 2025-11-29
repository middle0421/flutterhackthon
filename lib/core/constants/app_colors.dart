import 'package:flutter/material.dart';

/// アプリ全体の色定数
class AppColors {
  AppColors._();

  // プライマリカラー
  static const Color primaryPink = Color(0xFFEC407A);
  static const Color primaryPurple = Color(0xFF7B1FA2);

  // セカンダリカラー
  static const Color secondaryPink = Color(0xFFE91E63);
  static const Color secondaryPurple = Color(0xFF9C27B0);

  // 背景色
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundPinkLight = Color(0xFFFCE4EC);
  static const Color backgroundPurpleLight = Color(0xFFF3E5F5);

  // グラデーション
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryPink, primaryPurple],
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [primaryPink, secondaryPink],
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [primaryPurple, secondaryPurple],
  );

  static const LinearGradient onboardingBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundPinkLight, backgroundPurpleLight],
  );
}

/// 共通のBoxDecorationスタイル
class AppDecorations {
  AppDecorations._();

  /// カード用の影
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  /// ナビゲーションバー用の影
  static List<BoxShadow> get navBarShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, -2),
        ),
      ];

  /// ボタン用の影
  static List<BoxShadow> get buttonShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];
}
