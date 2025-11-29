import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../domain/models/mbti_type.dart';
import '../providers/mbti_selection_provider.dart';

class LoveTypeSelectionScreen extends ConsumerWidget {
  final VoidCallback onComplete;

  const LoveTypeSelectionScreen({super.key, required this.onComplete});

  static const _primaryPink = Color(0xFFEC407A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(selectedLoveTypeProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFCE4EC), // 淡いピンク
              Color(0xFFF3E5F5), // 淡い紫
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimens.x24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: Dimens.x32),
                // タイトル
                Text(
                  Strings.loveTypeTitle,
                  style: TextStyle(
                    fontSize: TextSizes.large,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: Dimens.x8),
                // サブタイトル
                Text(
                  Strings.loveTypeSubtitle,
                  style: TextStyle(
                    fontSize: TextSizes.extraSmall,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: Dimens.x24),

                // LoveTypeグリッド
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.9,
                        ),
                    itemCount: loveTypes.length,
                    itemBuilder: (context, index) {
                      final type = loveTypes[index];
                      final isSelected = selectedType?.code == type.code;
                      return _LoveTypeCard(
                        type: type,
                        isSelected: isSelected,
                        onTap: () {
                          ref.read(selectedLoveTypeProvider.notifier).state =
                              type;
                        },
                      );
                    },
                  ),
                ),

                // 選択中のタイプ説明カード
                if (selectedType != null) ...[
                  SizedBox(height: Dimens.x16),
                  _LoveTypeDescriptionCard(type: selectedType),
                ],

                SizedBox(height: Dimens.x16),

                // 決定ボタン
                SizedBox(
                  width: double.infinity,
                  height: Dimens.x50,
                  child: ElevatedButton(
                    onPressed: selectedType != null ? onComplete : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          selectedType != null
                              ? _primaryPink
                              : Colors.grey.shade300,
                      foregroundColor:
                          selectedType != null
                              ? Colors.white
                              : Colors.grey.shade500,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimens.x32),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      Strings.confirm,
                      style: TextStyle(
                        fontSize: TextSizes.medium,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Dimens.x32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoveTypeCard extends StatefulWidget {
  final LoveType type;
  final bool isSelected;
  final VoidCallback onTap;

  const _LoveTypeCard({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_LoveTypeCard> createState() => _LoveTypeCardState();
}

class _LoveTypeCardState extends State<_LoveTypeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  static const _primaryPink = Color(0xFFEC407A);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Dimens.x16),
                border:
                    widget.isSelected
                        ? Border.all(color: _primaryPink, width: 2)
                        : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: TextSizes.medium,
                    fontWeight: FontWeight.w600,
                    color:
                        widget.isSelected ? _primaryPink : Colors.grey.shade700,
                  ),
                  child: Text(widget.type.code),
                ),
              ),
            ),
            // チェックマーク
            if (widget.isSelected)
              Positioned(
                top: -8,
                right: -8,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(scale: value, child: child);
                  },
                  child: Container(
                    width: Dimens.x24,
                    height: Dimens.x24,
                    decoration: const BoxDecoration(
                      color: _primaryPink,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      size: Dimens.x16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LoveTypeDescriptionCard extends StatelessWidget {
  final LoveType type;

  const _LoveTypeDescriptionCard({required this.type});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey(type.code),
        width: double.infinity,
        padding: EdgeInsets.all(Dimens.x16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Dimens.x12),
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
              type.code,
              style: TextStyle(
                fontSize: TextSizes.large,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            SizedBox(height: Dimens.x4),
            Text(
              '${type.name} - ${type.description}',
              style: TextStyle(
                fontSize: TextSizes.small,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
