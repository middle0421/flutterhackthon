import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/chat/presentation/screens/chat_screen.dart';
import 'features/mbti_selection/presentation/screens/mbti_selection_screen.dart' show LoveTypeSelectionScreen;
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'features/onboarding/presentation/providers/onboarding_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  // DEBUG: 毎回オンボーディングを表示
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('onboarding_completed');

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Chat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AppStartup(),
    );
  }
}

// アプリのフロー状態
enum AppFlowState { onboarding, mbtiSelection, chat }

final appFlowProvider = StateProvider<AppFlowState>((ref) => AppFlowState.onboarding);

class AppStartup extends ConsumerWidget {
  const AppStartup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = ref.watch(isOnboardingCompletedProvider);
    final flowState = ref.watch(appFlowProvider);

    return isCompleted.when(
      data: (completed) {
        // 既にオンボーディング完了済みならチャットへ
        if (completed && flowState == AppFlowState.onboarding) {
          return const ChatScreen();
        }

        // フローに従って画面を表示
        switch (flowState) {
          case AppFlowState.onboarding:
            return OnboardingScreen(
              onComplete: () {
                ref.read(appFlowProvider.notifier).state = AppFlowState.mbtiSelection;
              },
            );
          case AppFlowState.mbtiSelection:
            return LoveTypeSelectionScreen(
              onComplete: () async {
                await ref.read(onboardingRepositoryProvider).setCompleted();
                ref.read(appFlowProvider.notifier).state = AppFlowState.chat;
              },
            );
          case AppFlowState.chat:
            return const ChatScreen();
        }
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const ChatScreen(),
    );
  }
}
