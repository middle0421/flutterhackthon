import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';

class AnalysisResultScreen extends StatelessWidget {
  final VoidCallback onNewAnalysis;

  const AnalysisResultScreen({
    super.key,
    required this.onNewAnalysis,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: _ResultAppBar(onNewAnalysis: onNewAnalysis),
      body: const SingleChildScrollView(
        child: Column(
          children: [
            _ScoreCard(),
            _AnalysisCard(),
            _AdviceCard(),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ResultAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onNewAnalysis;

  const _ResultAppBar({required this.onNewAnalysis});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        Strings.analysisResultTitle,
        style: TextStyle(
          fontSize: TextSizes.large,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade800,
        ),
      ),
      actions: [
        TextButton(
          onPressed: onNewAnalysis,
          child: Text(
            Strings.analysisNewAnalysis,
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: AppColors.primaryPink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.primaryPink.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(Dimens.x24),
      padding: EdgeInsets.all(Dimens.x24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Column(
        children: [
          // ハートアイコン
          Container(
            width: Dimens.x64,
            height: Dimens.x64,
            decoration: BoxDecoration(
              color: AppColors.primaryPink.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Dimens.x16),
            ),
            child: Icon(
              Icons.favorite_outline,
              color: AppColors.primaryPink,
              size: Dimens.x32,
            ),
          ),
          SizedBox(height: Dimens.x16),

          // 脈あり度ラベル
          Text(
            Strings.analysisScoreLabel,
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: Dimens.x8),

          // パーセント表示
          ShaderMask(
            shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
            child: Text(
              '65%',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: Dimens.x8),

          // ステータステキスト
          Text(
            '見込みあり！',
            style: TextStyle(
              fontSize: TextSizes.medium,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryPink,
            ),
          ),
          SizedBox(height: Dimens.x16),

          // プログレスバー
          Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: Colors.grey.shade200,
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.65,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: AppColors.primaryGradient,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalysisCard extends StatelessWidget {
  const _AnalysisCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Dimens.x24),
      padding: EdgeInsets.all(Dimens.x24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ヘッダー
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: Colors.blue,
                size: Dimens.x24,
              ),
              SizedBox(width: Dimens.x8),
              Text(
                Strings.analysisWhyTitle,
                style: TextStyle(
                  fontSize: TextSizes.large,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x24),

          // ポジティブな点
          _AnalysisSection(
            title: Strings.analysisPositiveTitle,
            color: Colors.green,
            items: const [
              '相手から積極的に会話を続けようとしている',
              '誘いを断らず、代替案を提示している',
              '絵文字を使って親しみやすい雰囲気を作っている',
            ],
          ),
          SizedBox(height: Dimens.x24),

          // 改善の余地
          _AnalysisSection(
            title: Strings.analysisImprovementTitle,
            color: Colors.orange,
            items: const [
              '相手からの質問が少なく、受け身な印象',
              'プライベートな話題への踏み込みが浅い',
            ],
          ),
        ],
      ),
    );
  }
}

class _AnalysisSection extends StatelessWidget {
  final String title;
  final Color color;
  final List<String> items;

  const _AnalysisSection({
    required this.title,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: Dimens.x8),
            Text(
              title,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        SizedBox(height: Dimens.x12),
        ...items.map((item) => Padding(
              padding: EdgeInsets.only(left: Dimens.x16, bottom: Dimens.x8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '•',
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(width: Dimens.x8),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: TextSizes.medium,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _AdviceCard extends StatelessWidget {
  const _AdviceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(Dimens.x24),
      padding: EdgeInsets.all(Dimens.x24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(Dimens.x16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ヘッダー
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: Dimens.x24,
              ),
              SizedBox(width: Dimens.x8),
              Text(
                Strings.analysisAdviceTitle,
                style: TextStyle(
                  fontSize: TextSizes.large,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),

          // アドバイスカード
          const _AdviceItem(
            number: 1,
            title: '具体的な日程を提案する',
            description: '「来週の土曜日はどう？」など、具体的な日時を提案すると相手も返事しやすくなります',
          ),
          SizedBox(height: Dimens.x12),
          const _AdviceItem(
            number: 2,
            title: '相手の好みを聞く',
            description: '「普段どんな映画見るの？」と質問して、相手への関心を示しましょう',
          ),
          SizedBox(height: Dimens.x12),
          const _AdviceItem(
            number: 3,
            title: 'もっと頻繁に連絡を取る',
            description: '日常的な会話を増やして、関係を深めていきましょう',
          ),
        ],
      ),
    );
  }
}

class _AdviceItem extends StatelessWidget {
  final int number;
  final String title;
  final String description;

  const _AdviceItem({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.x16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(Dimens.x12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$number',
            style: TextStyle(
              fontSize: TextSizes.large,
              fontWeight: FontWeight.bold,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          SizedBox(width: Dimens.x12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: Dimens.x4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: TextSizes.small,
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
