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

  void _onCorrection() {
    if (!_hasText) return;
    final message = _controller.text.trim();
    ref.read(correctionProvider.notifier).submitForCorrection(message);
    _controller.clear();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CorrectionScreen(showBackButton: true),
      ),
    );
  }

  void _onSuggestion() {
    if (!_hasText) return;
    final message = _controller.text.trim();
    ref.read(suggestionProvider.notifier).submitForSuggestion(message);
    _controller.clear();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SuggestionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const _AiAssistAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(Dimens.x24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Strings.aiAssistInputLabel,
                    style: TextStyle(
                      fontSize: TextSizes.medium,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: Dimens.x16),
                  _MessageInput(controller: _controller),
                ],
              ),
            ),
          ),
          _BottomButtons(
            isEnabled: _hasText,
            onCorrection: _onCorrection,
            onSuggestion: _onSuggestion,
          ),
        ],
      ),
    );
  }
}

class _AiAssistAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AiAssistAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        Strings.aiAssistTitle,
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

class _MessageInput extends StatelessWidget {
  final TextEditingController controller;

  const _MessageInput({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimens.x16),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: TextField(
        controller: controller,
        maxLines: 8,
        decoration: InputDecoration(
          hintText: Strings.aiAssistInputHint,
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
  }
}

class _BottomButtons extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onCorrection;
  final VoidCallback onSuggestion;

  const _BottomButtons({
    required this.isEnabled,
    required this.onCorrection,
    required this.onSuggestion,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(Dimens.x24),
        child: Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.edit,
                label: Strings.aiAssistCorrectionButton,
                color: AppColors.primaryPurple,
                isEnabled: isEnabled,
                onTap: onCorrection,
              ),
            ),
            SizedBox(width: Dimens.x16),
            Expanded(
              child: _ActionButton(
                icon: Icons.lightbulb_outline,
                label: Strings.aiAssistSuggestionButton,
                color: AppColors.primaryPink,
                isEnabled: isEnabled,
                onTap: onSuggestion,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isEnabled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isEnabled ? color : Colors.grey.shade300;

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        height: Dimens.x50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Dimens.x12),
          border: Border.all(
            color: activeColor,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: Dimens.x20,
              color: activeColor,
            ),
            SizedBox(width: Dimens.x8),
            Text(
              label,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w500,
                color: activeColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
