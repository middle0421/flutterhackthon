/// アプリ内文言の一元管理
///
/// 将来の多言語対応（i18n）を見据えた設計：
/// - 現在: 静的クラスでシンプルに管理
/// - 将来: flutter_localizations + ARBファイルへ移行可能
///   1. `flutter pub add flutter_localizations --sdk=flutter`
///   2. `lib/l10n/` に ARBファイルを配置
///   3. このファイルの文言をARBへ移行
///
/// 参考: https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization
library;

class Strings {
  Strings._();

  // ========== 共通 ==========
  static const String appName = 'Love AI';
  static const String confirm = '決定する';
  static const String skip = 'Skip';
  static const String next = 'Next';
  static const String start = 'はじめる';

  // ========== オンボーディング ==========
  static const String onboarding1Title = '恋の悩み、AIがサポート';
  static const String onboarding1Subtitle = 'あなたの恋愛を成功に導くパーソナルコンサルタント';
  static const String onboarding2Title = '脈あり診断';
  static const String onboarding2Subtitle = 'LINE履歴から好意を分析。相手の気持ちを可視化します。';
  static const String onboarding3Title = 'AI添削・AI提案';
  static const String onboarding3Subtitle = '良い返事例や改善点を教えてくれる。恋愛成功率アップ。';

  // ========== LoveType選択 ==========
  static const String loveTypeTitle = '相手のLoveTypeを設定';
  static const String loveTypeSubtitle = '気になる人のタイプを選択してください';

  // ========== ナビゲーション ==========
  static const String navHome = 'ホーム';
  static const String navAiAssist = '添削・提案';
  static const String navAnalysis = '分析';
  static const String navSettings = '設定';

  // ========== ホーム（脈あり診断） ==========
  static const String homeTitle = '脈あり診断';
  static const String homeSubtitle = 'あなたと相手のタイプを教えてください';
  static const String homeYourMbti = 'あなたのラブタイプ';
  static const String homePartnerMbti = '相手のラブタイプ';
  static const String homeYourMbtiHint = 'あなたのMBTIを選択';
  static const String homePartnerMbtiHint = '相手のMBTIを選択';
  static const String homeLineHistoryTitle = 'LINE履歴で精度アップ（任意）';
  static const String homeLineHistoryDescription = '履歴を入れると、より詳しい脈あり度が分かります';
  static const String homeAddLineHistory = '+ LINE履歴を追加する';
  static const String homeSubmitButton = '脈あり度を見る';
  static const String homeLineHistoryAdded = 'LINE履歴を追加しました';
  // LINE履歴モーダル
  static const String lineHistoryModalTitle = 'LINE履歴で精度アップ（任意）';
  static const String lineHistoryModalDescription = '履歴を入れると、より詳しい脈あり度が分かります';
  static const String lineHistoryUpload = 'ファイルをアップロード';
  static const String lineHistoryUploadFormat = '.txt形式';
  static const String lineHistoryOr = 'または';
  static const String lineHistoryPasteHint = 'LINEのトーク履歴を貼り付け';
  static const String lineHistoryCancel = 'キャンセル';
  // 最近のできごと
  static const String recentContextTitle = '最近のできごと';
  static const String recentContextDescription =
      '相手との最近のやりとりや出来事を書くと、より精度の高い診断ができます';
  static const String recentContextHint =
      '例：先週、一緒にカフェに行って2時間くらい話しました。相手から「また行こう」と言ってくれました。';

  // ========== AI添削・提案 ==========
  static const String aiAssistTitle = '添削・提案';
  static const String aiAssistTabCorrection = '添削';
  static const String aiAssistTabSuggestion = '提案';
  // 添削モード
  static const String aiAssistCorrectionLabel = '送りたいメッセージを入力してください';
  static const String aiAssistCorrectionDescription =
      '自分のメッセージをより良い印象に改善します。相手に伝わりやすく、好印象な表現を添削します。';
  static const String aiAssistCorrectionHint = 'あなたが送りたいメッセージを入力してください';
  static const String aiAssistCorrectionSubmit = 'AIで分析する';
  // 提案モード
  static const String aiAssistSuggestionLabel = '相手からのメッセージを入力してください';
  static const String aiAssistSuggestionDescription =
      '相手からのメッセージに対する返信案を作成します。自然で好印象な返し方を複数パターン提案します。';
  static const String aiAssistSuggestionHint = '相手から届いたメッセージを入力してください';
  static const String aiAssistSuggestionSubmit = 'AIで分析する';

  // ========== 添削 ==========
  static const String correctionTitle = '返信の添削';
  static const String correctionInputLabel = '送りたいメッセージを入力してください';
  static const String correctionInputHint = '例：今日暇だったら映画でも見に行かない？';
  static const String correctionSubmitButton = 'AIに添削してもらう';
  static const String correctionLoading = 'AI添削中...';
  static const String correctionLoadingSubtitle = '最適な表現を考えています';
  static const String correctionTapToEdit = 'タップして編集';
  static String correctionSuggestionCount(int count) => '$countパターンの改善案を考えました';
  static const String correctionCopy = 'コピー';
  static const String correctionCopied = 'コピーしました';
  static const String correctionReplyPrediction = '返信予測';
  static const String correctionErrorTitle = 'エラーが発生しました';
  static const String correctionErrorRetry = '再度お試しください';
  static const String correctionBack = '戻る';

  // ========== 提案 ==========
  static const String suggestionTitle = '返信の提案';
  static const String suggestionInputLabel = '相手から届いたメッセージを入力してください';
  static const String suggestionInputHint = '例：今度の週末、一緒に映画行かない？';
  static const String suggestionSubmitButton = 'AIに提案してもらう';
  static const String suggestionLoading = 'AI提案中...';
  static const String suggestionLoadingSubtitle = '最適な返信を考えています';
  static String suggestionCount(int count) => '$countパターンの返信案を考えました';
  static const String suggestionReceivedLabel = '相手からのメッセージ';
  static const String suggestionExpectedReaction = '相手の予想リアクション';

  // ========== 分析 ==========
  static const String analysisTitle = '脈あり診断';
  static const String analysisTabFile = 'ファイル';
  static const String analysisTabText = 'テキスト入力';
  static const String analysisUploadLabel = 'LINEトーク履歴ファイルをアップロード';
  static const String analysisClickToSelect = 'クリックしてファイルを選択';
  static const String analysisFileFormat = '.txt形式のLINE履歴';
  static const String analysisTextHint = '''LINEのトーク履歴を貼り付けてください

例：
2022/08/17(水)
11:37\t相手\tこんにちは！
11:41\tあなた\t今度映画見に行かない？
11:42\t相手\tいいね！何見たい？''';
  static const String analysisButton = '分析する';
  static String analysisCharCount(int count) => '$count 文字読み込み完了';
  static const String analysisLoading = 'AI分析中...';
  static const String analysisLoadingSubtitle = 'やり取りを詳しく分析しています';

  // 分析結果
  static const String analysisResultTitle = '脈あり診断結果';
  static const String analysisNewAnalysis = '新しく分析';
  static const String analysisScoreLabel = '脈あり度';
  static const String analysisWhyTitle = 'なぜこの度合い？';
  static const String analysisPositiveTitle = 'ポジティブな点';
  static const String analysisImprovementTitle = '改善の余地';
  static const String analysisAdviceTitle = '何を頑張ればいい？';
}
