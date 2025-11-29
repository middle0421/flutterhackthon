import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../../core/widgets/loading_state.dart';
import 'analysis_result_screen.dart';

// 入力モード
enum InputMode { file, text }

// 分析状態
enum AnalysisStatus { initial, loading, success, error }

// 選択されたファイルの状態
class SelectedFile {
  final String name;
  final String content;
  final String preview;

  const SelectedFile({
    required this.name,
    required this.content,
    required this.preview,
  });
}

final inputModeProvider = StateProvider<InputMode>((ref) => InputMode.file);
final selectedFileProvider = StateProvider<SelectedFile?>((ref) => null);
final textInputProvider = StateProvider<String>((ref) => '');
final analysisStatusProvider = StateProvider<AnalysisStatus>(
  (ref) => AnalysisStatus.initial,
);

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analysisStatus = ref.watch(analysisStatusProvider);

    // 結果画面は別のScaffoldを使用
    if (analysisStatus == AnalysisStatus.success) {
      return AnalysisResultScreen(onNewAnalysis: _onNewAnalysis);
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const _AnalysisAppBar(),
      body: switch (analysisStatus) {
        AnalysisStatus.loading => LoadingState.pink(
          title: Strings.analysisLoading,
          subtitle: Strings.analysisLoadingSubtitle,
        ),
        AnalysisStatus.error => const SizedBox.shrink(), // TODO: エラー画面
        _ => _InputBody(
          textController: _textController,
          onPickFile: () => _pickFile(context),
          onAnalyze: _onAnalyze,
        ),
      },
    );
  }

  void _onNewAnalysis() {
    ref.read(analysisStatusProvider.notifier).state = AnalysisStatus.initial;
    ref.read(selectedFileProvider.notifier).state = null;
    ref.read(textInputProvider.notifier).state = '';
    _textController.clear();
  }

  void _onAnalyze() {
    // ローディング状態に変更
    ref.read(analysisStatusProvider.notifier).state = AnalysisStatus.loading;

    // TODO: 実際の分析処理を実装
    // 今はデモ用に2秒後に結果画面へ
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        ref.read(analysisStatusProvider.notifier).state =
            AnalysisStatus.success;
      }
    });
  }

  Future<void> _pickFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final bytes = file.bytes;

        if (bytes != null) {
          final content = String.fromCharCodes(bytes);
          final lines = content.split('\n');
          final preview = lines.take(5).join('\n');

          ref.read(selectedFileProvider.notifier).state = SelectedFile(
            name: file.name,
            content: content,
            preview: preview,
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ファイルの読み込みに失敗しました: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _InputBody extends ConsumerWidget {
  final TextEditingController textController;
  final VoidCallback onPickFile;
  final VoidCallback onAnalyze;

  const _InputBody({
    required this.textController,
    required this.onPickFile,
    required this.onAnalyze,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inputMode = ref.watch(inputModeProvider);
    final selectedFile = ref.watch(selectedFileProvider);
    final textInput = ref.watch(textInputProvider);

    final hasContent =
        inputMode == InputMode.file
            ? selectedFile != null
            : textInput.trim().isNotEmpty;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(Dimens.x24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InputModeToggle(
                  currentMode: inputMode,
                  onModeChanged: (mode) {
                    ref.read(inputModeProvider.notifier).state = mode;
                  },
                ),
                SizedBox(height: Dimens.x16),
                if (inputMode == InputMode.file)
                  _FileInputArea(
                    selectedFile: selectedFile,
                    onPickFile: onPickFile,
                    onRemoveFile: () {
                      ref.read(selectedFileProvider.notifier).state = null;
                    },
                  )
                else
                  _TextInputArea(
                    controller: textController,
                    onChanged: (value) {
                      ref.read(textInputProvider.notifier).state = value;
                    },
                  ),
              ],
            ),
          ),
        ),
        _AnalyzeButton(isEnabled: hasContent, onTap: onAnalyze),
      ],
    );
  }
}

class _AnalysisAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AnalysisAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        Strings.analysisTitle,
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
          color: AppColors.primaryPink.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _InputModeToggle extends StatelessWidget {
  final InputMode currentMode;
  final ValueChanged<InputMode> onModeChanged;

  const _InputModeToggle({
    required this.currentMode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Dimens.x50,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(Dimens.x12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleButton(
              icon: Icons.upload_outlined,
              label: Strings.analysisTabFile,
              isSelected: currentMode == InputMode.file,
              onTap: () => onModeChanged(InputMode.file),
            ),
          ),
          Expanded(
            child: _ToggleButton(
              icon: Icons.edit,
              label: Strings.analysisTabText,
              isSelected: currentMode == InputMode.text,
              onTap: () => onModeChanged(InputMode.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.all(Dimens.x4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryPink : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimens.x8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: Dimens.x20,
              color: isSelected ? Colors.white : Colors.grey.shade600,
            ),
            SizedBox(width: Dimens.x8),
            Text(
              label,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileInputArea extends StatelessWidget {
  final SelectedFile? selectedFile;
  final VoidCallback onPickFile;
  final VoidCallback onRemoveFile;

  const _FileInputArea({
    required this.selectedFile,
    required this.onPickFile,
    required this.onRemoveFile,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedFile != null) {
      return _FileSelectedCard(file: selectedFile!, onRemove: onRemoveFile);
    }
    return _FileUploadArea(onTap: onPickFile);
  }
}

class _FileUploadArea extends StatelessWidget {
  final VoidCallback onTap;

  const _FileUploadArea({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(Dimens.x32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Dimens.x16),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Column(
          children: [
            Container(
              width: Dimens.x64,
              height: Dimens.x64,
              decoration: BoxDecoration(
                gradient: AppColors.pinkGradient,
                borderRadius: BorderRadius.circular(Dimens.x16),
              ),
              child: Icon(
                Icons.upload_outlined,
                color: Colors.white,
                size: Dimens.x32,
              ),
            ),
            SizedBox(height: Dimens.x16),
            Text(
              Strings.analysisClickToSelect,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            SizedBox(height: Dimens.x8),
            Text(
              Strings.analysisFileFormat,
              style: TextStyle(
                fontSize: TextSizes.small,
                color: AppColors.primaryPink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileSelectedCard extends StatelessWidget {
  final SelectedFile file;
  final VoidCallback onRemove;

  const _FileSelectedCard({required this.file, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Dimens.x16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        border: Border.all(color: AppColors.primaryPink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: Dimens.x50,
                height: Dimens.x50,
                decoration: BoxDecoration(
                  color: AppColors.primaryPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(Dimens.x12),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: AppColors.primaryPink,
                  size: Dimens.x24,
                ),
              ),
              SizedBox(width: Dimens.x12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      style: TextStyle(
                        fontSize: TextSizes.medium,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: Dimens.x4),
                    Text(
                      Strings.analysisCharCount(file.content.length),
                      style: TextStyle(
                        fontSize: TextSizes.small,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onRemove,
                child: Icon(
                  Icons.close,
                  color: Colors.grey.shade400,
                  size: Dimens.x24,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.x16),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(Dimens.x12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(Dimens.x8),
            ),
            child: Text(
              file.preview,
              style: TextStyle(
                fontSize: TextSizes.small,
                color: Colors.grey.shade700,
                height: 1.5,
                fontFamily: 'monospace',
              ),
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _TextInputArea extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _TextInputArea({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        maxLines: 12,
        decoration: InputDecoration(
          hintText: Strings.analysisTextHint,
          hintStyle: TextStyle(
            fontSize: TextSizes.medium,
            color: Colors.grey.shade400,
            height: 1.5,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(Dimens.x16),
        ),
        style: TextStyle(
          fontSize: TextSizes.medium,
          color: Colors.grey.shade800,
          height: 1.5,
        ),
      ),
    );
  }
}

class _AnalyzeButton extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onTap;

  const _AnalyzeButton({required this.isEnabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(Dimens.x24),
        child: SizedBox(
          width: double.infinity,
          height: Dimens.x50,
          child: ElevatedButton.icon(
            onPressed: isEnabled ? onTap : null,
            icon: Icon(Icons.bar_chart, size: Dimens.x24),
            label: Text(
              Strings.analysisButton,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isEnabled ? AppColors.primaryPink : Colors.grey.shade300,
              foregroundColor: isEnabled ? Colors.white : Colors.grey.shade500,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimens.x32),
              ),
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }
}
