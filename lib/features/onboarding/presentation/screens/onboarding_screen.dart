import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 上部: 画像エリア (65%)
          Expanded(
            flex: 65,
            child: PageView.builder(
              controller: _pageController,
              itemCount: onboardingPages.length,
              onPageChanged: (index) {
                ref.read(onboardingPageIndexProvider.notifier).state = index;
              },
              itemBuilder: (context, index) {
                final page = onboardingPages[index];
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: page.gradientColors,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      page.icon,
                      size: 120,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                );
              },
            ),
          ),

          // 下部: テキスト + ナビゲーション (35%)
          Expanded(
            flex: 35,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // タイトル
                  Text(
                    onboardingPages[currentIndex].title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // サブタイトル
                  Text(
                    onboardingPages[currentIndex].subtitle,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                  ),

                  const Spacer(),

                  // ナビゲーション: Skip | ・・・ | Next
                  SafeArea(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Skip
                        TextButton(
                          onPressed: _skip,
                          child: Text(
                            'Skip',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 16,
                            ),
                          ),
                        ),

                        // ドットインジケーター
                        Row(
                          children: List.generate(
                            onboardingPages.length,
                            (index) => _buildDot(index == currentIndex),
                          ),
                        ),

                        // Next / Start
                        TextButton(
                          onPressed: _nextPage,
                          child: Text(
                            isLastPage ? 'Start' : 'Next',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? Colors.grey[800] : Colors.grey[400],
      ),
    );
  }
}
