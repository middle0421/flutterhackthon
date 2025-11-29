import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../../core/widgets/diagnosis_widgets.dart';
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

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // 2秒後に結果を表示
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: SafeArea(child: DiagnosisLoading()));
    }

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
      body: DiagnosisResultContent(
        yourMbti: widget.yourMbti,
        partnerMbti: widget.partnerMbti,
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
