import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/dimens.dart';
import '../constants/text_sizes.dart';

/// 共通ローディング画面Widget
class LoadingState extends StatelessWidget {
  final Color color;
  final String title;
  final String subtitle;

  const LoadingState({
    super.key,
    this.color = AppColors.primaryPink,
    required this.title,
    required this.subtitle,
  });

  /// ピンク色のローディング（添削用）
  factory LoadingState.pink({
    required String title,
    required String subtitle,
  }) {
    return LoadingState(
      color: AppColors.primaryPink,
      title: title,
      subtitle: subtitle,
    );
  }

  /// 紫色のローディング（提案用）
  factory LoadingState.purple({
    required String title,
    required String subtitle,
  }) {
    return LoadingState(
      color: AppColors.primaryPurple,
      title: title,
      subtitle: subtitle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _LoadingIndicator(color: color),
          SizedBox(height: Dimens.x24),
          Text(
            title,
            style: TextStyle(
              fontSize: TextSizes.large,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          SizedBox(height: Dimens.x8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  final Color color;

  const _LoadingIndicator({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimens.x24),
      ),
      child: Center(
        child: SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ),
    );
  }
}
