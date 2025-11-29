import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/text_sizes.dart';

// 添削提案のモデル
class CorrectionSuggestion {
  final String emoji;
  final String title;
  final String correctedMessage;
  final List<String> tips;
  final String? replyPrediction;

  const CorrectionSuggestion({
    required this.emoji,
    required this.title,
    required this.correctedMessage,
    required this.tips,
    this.replyPrediction,
  });
}

// 画面の状態
enum CorrectionState { input, loading, result }

class CorrectionScreen extends StatefulWidget {
  final bool showBackButton;

  const CorrectionScreen({super.key, this.showBackButton = false});

  @override
  State<CorrectionScreen> createState() => _CorrectionScreenState();
}

class _CorrectionScreenState extends State<CorrectionScreen> {
  final _controller = TextEditingController();
  bool _hasText = false;
  CorrectionState _state = CorrectionState.input;
  String _originalMessage = '';
  List<CorrectionSuggestion> _suggestions = [];

  static const _primaryPink = Color(0xFFEC407A);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_hasText) return;

    setState(() {
      _originalMessage = _controller.text.trim();
      _state = CorrectionState.loading;
    });

    // モックのAI応答（実際はAPIを呼び出す）
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _suggestions = [
        CorrectionSuggestion(
          emoji: '😊',
          title: '丁寧で好印象',
          correctedMessage: '今週末もし予定が空いてたら、気になってる映画があるんだけど一緒に見に行かない？😊',
          tips: [
            '具体的な日時を提案することで、相手が予定を立てやすい',
            '「暇だったら」→「予定が空いてたら」で丁寧な印象に',
          ],
          replyPrediction: 'いいね！何の映画？見たいって思ってたやつかな？😊',
        ),
        CorrectionSuggestion(
          emoji: '✨',
          title: '自然な誘い方',
          correctedMessage: 'この前話してた映画、今週末やってるみたい！一緒に見に行きたいな',
          tips: [
            '以前の会話を引用することで自然な流れに',
            '「見に行きたいな」で押し付けがましくない表現',
          ],
          replyPrediction: 'あ、覚えててくれたんだ！行きたい✨',
        ),
        CorrectionSuggestion(
          emoji: '🥰',
          title: '親しみやすい',
          correctedMessage: '週末空いてる？気になってる映画あって、〇〇ちゃんと見たら楽しそうだなって思って😊',
          tips: [
            '相手の名前を入れることで特別感を演出',
            '「楽しそう」とポジティブな期待を伝える',
          ],
          replyPrediction: '私と？嬉しい💕週末大丈夫だよ！',
        ),
      ];
      _state = CorrectionState.result;
    });
  }

  void _editMessage() {
    _controller.text = _originalMessage;
    setState(() {
      _state = CorrectionState.input;
    });
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('コピーしました'),
        duration: const Duration(seconds: 1),
        backgroundColor: _primaryPink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: widget.showBackButton
          ? Padding(
              padding: EdgeInsets.all(Dimens.x8),
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.grey.shade700,
                    size: Dimens.x24,
                  ),
                ),
              ),
            )
          : null,
      title: Text(
        '返信の添削',
        style: TextStyle(
          fontSize: TextSizes.large,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade800,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: _primaryPink.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_state) {
      case CorrectionState.input:
        return _buildInputState();
      case CorrectionState.loading:
        return _buildLoadingState();
      case CorrectionState.result:
        return _buildResultState();
    }
  }

  Widget _buildInputState() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(Dimens.x24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '送りたいメッセージを入力してください',
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: Dimens.x16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(Dimens.x16),
                    border: Border.all(
                      color: _primaryPink.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText: '例：今日暇だったら映画でも見に行かない？',
                      hintStyle: TextStyle(
                        fontSize: TextSizes.medium,
                        color: Colors.grey.shade400,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(Dimens.x16),
                    ),
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(Dimens.x24),
            child: SizedBox(
              width: double.infinity,
              height: Dimens.x50,
              child: ElevatedButton(
                onPressed: _hasText ? _onSubmit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _hasText ? _primaryPink : Colors.grey.shade300,
                  foregroundColor: _hasText ? Colors.white : Colors.grey.shade500,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimens.x32),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'AIに添削してもらう',
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: _primaryPink.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Dimens.x24),
            ),
            child: Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(_primaryPink),
                ),
              ),
            ),
          ),
          SizedBox(height: Dimens.x24),
          Text(
            'AI添削中...',
            style: TextStyle(
              fontSize: TextSizes.large,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          SizedBox(height: Dimens.x8),
          Text(
            '最適な表現を考えています',
            style: TextStyle(
              fontSize: TextSizes.medium,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultState() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Dimens.x24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 元のメッセージ
          GestureDetector(
            onTap: _editMessage,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(Dimens.x16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Dimens.x16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _originalMessage,
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: Dimens.x8),
                  Text(
                    'タップして編集',
                    style: TextStyle(
                      fontSize: TextSizes.small,
                      color: _primaryPink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: Dimens.x24),

          // 改善案ヘッダー
          Row(
            children: [
              Text(
                '✨',
                style: TextStyle(fontSize: TextSizes.large),
              ),
              SizedBox(width: Dimens.x8),
              Text(
                '${_suggestions.length}パターンの改善案を考えました',
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),

          // 提案カード
          ..._suggestions.map((suggestion) => _SuggestionCard(
                suggestion: suggestion,
                onCopy: () => _copyToClipboard(suggestion.correctedMessage),
              )),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final CorrectionSuggestion suggestion;
  final VoidCallback onCopy;

  const _SuggestionCard({
    required this.suggestion,
    required this.onCopy,
  });

  static const _primaryPink = Color(0xFFEC407A);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: Dimens.x16),
      padding: EdgeInsets.all(Dimens.x16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // タイトル
          Row(
            children: [
              Text(
                suggestion.emoji,
                style: TextStyle(fontSize: TextSizes.large),
              ),
              SizedBox(width: Dimens.x8),
              Text(
                suggestion.title,
                style: TextStyle(
                  fontSize: TextSizes.medium,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x12),

          // 添削後のメッセージ
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(Dimens.x16),
            decoration: BoxDecoration(
              color: _primaryPink.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Dimens.x12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.correctedMessage,
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    color: Colors.grey.shade800,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: Dimens.x12),
                GestureDetector(
                  onTap: onCopy,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.copy,
                        size: Dimens.x16,
                        color: _primaryPink,
                      ),
                      SizedBox(width: Dimens.x4),
                      Text(
                        'コピー',
                        style: TextStyle(
                          fontSize: TextSizes.small,
                          color: _primaryPink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: Dimens.x12),

          // ポイント
          ...suggestion.tips.map((tip) => Padding(
                padding: EdgeInsets.only(bottom: Dimens.x8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: Dimens.x8),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _primaryPink,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: Dimens.x8),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          fontSize: TextSizes.small,
                          color: Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),

          // 返信予測
          if (suggestion.replyPrediction != null) ...[
            SizedBox(height: Dimens.x8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(Dimens.x12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(Dimens.x8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '返信予測',
                    style: TextStyle(
                      fontSize: TextSizes.extraSmall,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  SizedBox(height: Dimens.x4),
                  Text(
                    suggestion.replyPrediction!,
                    style: TextStyle(
                      fontSize: TextSizes.small,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
