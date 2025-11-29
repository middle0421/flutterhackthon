import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/dimens.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/text_sizes.dart';
import '../../domain/models/onboarding_page.dart';
import '../providers/onboarding_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    final currentIndex = ref.read(onboardingPageIndexProvider);
    if (currentIndex < onboardingPages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _complete();
    }
  }

  void _skip() => _complete();

  Future<void> _complete() async {
    final repository = ref.read(onboardingRepositoryProvider);
    await repository.setCompleted();
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(onboardingPageIndexProvider);
    final isLastPage = currentIndex == onboardingPages.length - 1;
    final page = onboardingPages[currentIndex];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: page.gradientColors,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // 画面全体でスワイプ可能なPageView
              PageView.builder(
                controller: _pageController,
                itemCount: onboardingPages.length,
                onPageChanged: (index) {
                  ref.read(onboardingPageIndexProvider.notifier).state = index;
                },
                itemBuilder: (context, index) {
                  final pageData = onboardingPages[index];
                  return Column(
                    children: [
                      // 上部: アイコンカードエリア
                      Expanded(
                        flex: 60,
                        child: Center(child: _IconCard(page: pageData)),
                      ),
                      // 下部: テキストエリア
                      Expanded(
                        flex: 40,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            Dimens.x24,
                            0,
                            Dimens.x24,
                            Dimens.x16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Spacer(),
                              // タイトル
                              Text(
                                pageData.title,
                                style: TextStyle(
                                  fontSize: TextSizes.large,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: Dimens.x12),
                              // サブタイトル
                              Text(
                                pageData.subtitle,
                                style: TextStyle(
                                  fontSize: TextSizes.small,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  height: 1.5,
                                ),
                              ),
                              // ナビゲーション用のスペース確保
                              SizedBox(height: Dimens.x80),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              // 固定ナビゲーション（ドット + ボタン）
              Positioned(
                left: Dimens.x24,
                right: Dimens.x24,
                bottom: Dimens.x16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ドットインジケーター
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        onboardingPages.length,
                        (index) =>
                            _DotIndicator(isActive: index == currentIndex),
                      ),
                    ),
                    SizedBox(height: Dimens.x12),
                    // Skip / Next
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _skip,
                          child: Text(
                            Strings.skip,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: TextSizes.medium,
                            ),
                          ),
                        ),
                        // Nextボタン
                        TextButton(
                          onPressed: _nextPage,
                          child: Text(
                            isLastPage ? Strings.start : Strings.next,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: TextSizes.medium,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconCard extends StatelessWidget {
  final OnboardingPage page;

  const _IconCard({required this.page});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // メインカード
        Container(
          width: Dimens.x180,
          height: Dimens.x180,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(Dimens.x32),
          ),
          child: Center(
            child: Icon(page.mainIcon, size: Dimens.x80, color: Colors.white),
          ),
        ),
        // サブアイコン（右上または右下）
        Positioned(
          right: -20,
          bottom: page.subIcon == Icons.favorite ? null : -10,
          top: page.subIcon == Icons.favorite ? -10 : null,
          child: Icon(
            page.subIcon,
            size: Dimens.x50,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}

class _DotIndicator extends StatelessWidget {
  final bool isActive;

  const _DotIndicator({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: EdgeInsets.symmetric(horizontal: Dimens.x4),
      width: isActive ? Dimens.x24 : Dimens.x8,
      height: Dimens.x8,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(Dimens.x4),
      ),
    );
  }
}
