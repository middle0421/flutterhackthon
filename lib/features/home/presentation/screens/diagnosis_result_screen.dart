import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../../core/widgets/diagnosis_widgets.dart';
import '../../../mbti_selection/domain/models/mbti_type.dart';
import '../../data/diagnosis_repository.dart';
import '../../domain/models/diagnosis_result.dart';

class DiagnosisResultScreen extends StatefulWidget {
  final LoveType yourMbti;
  final LoveType partnerMbti;
  final String? lineHistory;
  final String? recentContext;

  const DiagnosisResultScreen({
    super.key,
    required this.yourMbti,
    required this.partnerMbti,
    this.lineHistory,
    this.recentContext,
  });

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  final _repository = DiagnosisRepository();
  bool _isLoading = true;
  DiagnosisResult? _result;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDiagnosis();
  }

  Future<void> _loadDiagnosis() async {
    try {
      final result = await _repository.getDiagnosis(
        yourTypeCode: widget.yourMbti.code,
        partnerTypeCode: widget.partnerMbti.code,
        lineHistory: widget.lineHistory,
        recentContext: widget.recentContext,
      );
      if (mounted) {
        setState(() {
          _result = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: SafeArea(child: DiagnosisLoading()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: _buildAppBar(),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(Dimens.x24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                SizedBox(height: Dimens.x16),
                Text(
                  '診断に失敗しました',
                  style: TextStyle(
                    fontSize: TextSizes.large,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: Dimens.x8),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    fontSize: TextSizes.small,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: Dimens.x24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                    });
                    _loadDiagnosis();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPink,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('再試行'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: _buildAppBar(),
      body: DiagnosisResultContent(
        yourMbti: widget.yourMbti,
        partnerMbti: widget.partnerMbti,
        result: _result!,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(Dimens.x24),
          child: SizedBox(
            width: double.infinity,
            height: Dimens.x56,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, _result),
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

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.pop(context, _result),
      ),
      title: Text(
        '診断結果',
        style: TextStyle(
          fontSize: TextSizes.large,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }
}
