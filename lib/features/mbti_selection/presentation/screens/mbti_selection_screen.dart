import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../domain/models/mbti_type.dart';

class LoveTypeSelectionScreen extends ConsumerStatefulWidget {
  final String title;
  final LoveType? initialSelection;

  const LoveTypeSelectionScreen({
    super.key,
    required this.title,
    this.initialSelection,
  });

  static const _primaryPink = Color(0xFFEC407A);

  @override
  ConsumerState<LoveTypeSelectionScreen> createState() =>
      _LoveTypeSelectionScreenState();
}

class _LoveTypeSelectionScreenState
    extends ConsumerState<LoveTypeSelectionScreen> {
  LoveType? _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialSelection;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          style: TextStyle(
            fontSize: TextSizes.large,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
      ),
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
                SizedBox(height: Dimens.x16),
                // サブタイトル
                Text(
                  Strings.loveTypeSubtitle,
                  style: TextStyle(
                    fontSize: TextSizes.extraSmall,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: Dimens.x24),

                // LoveTypeグリッド（2列）
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.3,
                        ),
                    itemCount: loveTypes.length,
                    itemBuilder: (context, index) {
                      final type = loveTypes[index];
                      final isSelected = _selectedType?.code == type.code;
                      return _LoveTypeCard(
                        type: type,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() => _selectedType = type);
                        },
                      );
                    },
                  ),
                ),

                SizedBox(height: Dimens.x16),

                // 決定ボタン
                SizedBox(
                  width: double.infinity,
                  height: Dimens.x50,
                  child: ElevatedButton(
                    onPressed:
                        _selectedType != null
                            ? () => Navigator.pop(context, _selectedType)
                            : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _selectedType != null
                              ? LoveTypeSelectionScreen._primaryPink
                              : Colors.grey.shade300,
                      foregroundColor:
                          _selectedType != null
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

class _LoveTypeCard extends StatelessWidget {
  final LoveType type;
  final bool isSelected;
  final VoidCallback onTap;

  static const _primaryPink = Color(0xFFEC407A);

  const _LoveTypeCard({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Dimens.x16),
          border: isSelected ? Border.all(color: _primaryPink, width: 2) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 絵文字
            Text(type.emoji, style: const TextStyle(fontSize: 32)),
            SizedBox(height: Dimens.x8),
            // 名前
            Text(
              type.name,
              style: TextStyle(
                fontSize: TextSizes.medium,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Dimens.x4),
            // コード
            Text(
              type.code,
              style: TextStyle(
                fontSize: TextSizes.small,
                color: isSelected ? _primaryPink : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
