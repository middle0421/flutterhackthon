import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../../correction/presentation/providers/correction_provider.dart';
import '../../../correction/presentation/screens/correction_screen.dart';
import '../../../suggestion/presentation/providers/suggestion_provider.dart';
import '../../../suggestion/presentation/screens/suggestion_screen.dart';

// 入力モード
enum AiAssistMode { correction, suggestion }

final aiAssistModeProvider = StateProvider<AiAssistMode>(
  (ref) => AiAssistMode.correction,
);

class AiAssistSelectionScreen extends ConsumerStatefulWidget {
  const AiAssistSelectionScreen({super.key});

  @override
  ConsumerState<AiAssistSelectionScreen> createState() =>
      _AiAssistSelectionScreenState();
}

class _AiAssistSelectionScreenState
    extends ConsumerState<AiAssistSelectionScreen> {
  final _controller = TextEditingController();
  bool _hasText = false;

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

  void _onSubmit() {
    if (!_hasText) return;
    final message = _controller.text.trim();
    final mode = ref.read(aiAssistModeProvider);

    if (mode == AiAssistMode.correction) {
      ref.read(correctionProvider.notifier).submitForCorrection(message);
      _controller.clear();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const CorrectionScreen(showBackButton: true),
        ),
      );
    } else {
      ref.read(suggestionProvider.notifier).submitForSuggestion(message);
      _controller.clear();
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const SuggestionScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(aiAssistModeProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: _AiAssistAppBar(
        currentMode: mode,
        onModeChanged: (newMode) {
          ref.read(aiAssistModeProvider.notifier).state = newMode;
        },
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
              padding: EdgeInsets.all(Dimens.x24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ラベル
                  Text(
                    mode == AiAssistMode.correction
                        ? Strings.aiAssistCorrectionLabel
                        : Strings.aiAssistSuggestionLabel,
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: Dimens.x8),

                  // 説明文
                  _DescriptionBox(
                    description:
                        mode == AiAssistMode.correction
                            ? Strings.aiAssistCorrectionDescription
                            : Strings.aiAssistSuggestionDescription,
                    color:
                        mode == AiAssistMode.correction
                            ? AppColors.primaryPurple
                            : AppColors.primaryPink,
                  ),
                  SizedBox(height: Dimens.x16),

                  // 入力エリア
                  _MessageInput(
                    controller: _controller,
                    hintText:
                        mode == AiAssistMode.correction
                            ? Strings.aiAssistCorrectionHint
                            : Strings.aiAssistSuggestionHint,
                    borderColor:
                        mode == AiAssistMode.correction
                            ? AppColors.primaryPurple
                            : AppColors.primaryPink,
                    hasText: _hasText,
                    isCorrection: mode == AiAssistMode.correction,
                  ),
                  SizedBox(height: Dimens.x16),
                  // 注意メッセージ
                  const _AiDisclaimerBox(),
                ],
              ),
            ),
          ),
          _SubmitButton(mode: mode, isEnabled: _hasText, onTap: _onSubmit),
        ],
        ),
      ),
    );
  }
}

class _AiAssistAppBar extends StatelessWidget implements PreferredSizeWidget {
  final AiAssistMode currentMode;
  final ValueChanged<AiAssistMode> onModeChanged;

  const _AiAssistAppBar({
    required this.currentMode,
    required this.onModeChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: Dimens.x16,
      title: _ModeToggle(
        currentMode: currentMode,
        onModeChanged: onModeChanged,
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

class _ModeToggle extends StatelessWidget {
  final AiAssistMode currentMode;
  final ValueChanged<AiAssistMode> onModeChanged;

  const _ModeToggle({required this.currentMode, required this.onModeChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToggleButton(
          icon: Icons.edit_outlined,
          label: Strings.aiAssistTabCorrection,
          color: AppColors.primaryPurple,
          isSelected: currentMode == AiAssistMode.correction,
          onTap: () => onModeChanged(AiAssistMode.correction),
        ),
        _ToggleButton(
          icon: Icons.lightbulb_outline,
          label: Strings.aiAssistTabSuggestion,
          color: AppColors.primaryPink,
          isSelected: currentMode == AiAssistMode.suggestion,
          onTap: () => onModeChanged(AiAssistMode.suggestion),
        ),
      ],
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: Dimens.x20),
      label: Text(
        label,
        style: TextStyle(
          fontSize: TextSizes.medium,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          isSelected ? color : Colors.transparent,
        ),
        foregroundColor: WidgetStatePropertyAll(
          isSelected ? Colors.white : Colors.grey.shade500,
        ),
        elevation: WidgetStatePropertyAll(isSelected ? 2.0 : 0.0),
        shadowColor: WidgetStatePropertyAll(
          isSelected ? color.withValues(alpha: 0.5) : Colors.transparent,
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.x28),
          ),
        ),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        animationDuration: Duration.zero,
      ),
    );
  }
}

class _DescriptionBox extends StatelessWidget {
  final String description;
  final Color color;

  const _DescriptionBox({required this.description, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Dimens.x12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimens.x12),
      ),
      child: Text(
        description,
        style: TextStyle(
          fontSize: TextSizes.extraSmall,
          color: Colors.grey.shade700,
          height: 1.5,
        ),
      ),
    );
  }
}

class _MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Color borderColor;
  final bool hasText;
  final bool isCorrection;

  const _MessageInput({
    required this.controller,
    required this.hintText,
    required this.borderColor,
    required this.hasText,
    required this.isCorrection,
  });

  @override
  Widget build(BuildContext context) {
    final messageBox = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        border: Border.all(
          color: hasText ? borderColor : Colors.grey.shade200,
          width: hasText ? 2 : 1,
        ),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: TextField(
        controller: controller,
        maxLines: 8,
        decoration: InputDecoration(
          hintText: hintText,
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
    );

    final avatar = Container(
      width: Dimens.x40,
      height: Dimens.x40,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
    );

    // 添削: 右側（自分）、提案: 左側（相手）
    if (isCorrection) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: messageBox),
          SizedBox(width: Dimens.x12),
          avatar,
        ],
      );
    } else {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatar,
          SizedBox(width: Dimens.x12),
          Expanded(child: messageBox),
        ],
      );
    }
  }
}

class _SubmitButton extends StatelessWidget {
  final AiAssistMode mode;
  final bool isEnabled;
  final VoidCallback onTap;

  const _SubmitButton({
    required this.mode,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        mode == AiAssistMode.correction
            ? AppColors.primaryPurple
            : AppColors.primaryPink;
    final buttonText =
        mode == AiAssistMode.correction
            ? Strings.aiAssistCorrectionSubmit
            : Strings.aiAssistSuggestionSubmit;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.x24,
          vertical: Dimens.x12,
        ),
        child: SizedBox(
          width: double.infinity,
          height: Dimens.x56,
          child: ElevatedButton.icon(
            onPressed: isEnabled ? onTap : null,
            icon: Icon(Icons.auto_awesome, size: Dimens.x20),
            label: Text(
              buttonText,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isEnabled ? color : Colors.grey.shade300,
              foregroundColor: isEnabled ? Colors.white : Colors.grey.shade500,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimens.x8),
              ),
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }
}

class _AiDisclaimerBox extends StatelessWidget {
  const _AiDisclaimerBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.x16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(Dimens.x12),
        border: Border.all(
          color: const Color(0xFFFFE082),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: Dimens.x20,
            color: const Color(0xFFFFB300),
          ),
          SizedBox(width: Dimens.x12),
          Expanded(
            child: Text(
              'AIが提案するメッセージは参考です。必ず内容を確認してから送信してくださいね✨',
              style: TextStyle(
                fontSize: TextSizes.small,
                color: const Color(0xFF8D6E00),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
