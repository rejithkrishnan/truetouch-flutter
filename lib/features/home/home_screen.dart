import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/services/audio_service.dart';
import '../../shared/widgets/animated_background.dart';
import '../../shared/widgets/premium_animated_text.dart';
import '../../shared/widgets/child_onboarding_dialog.dart';
import 'widgets/activity_card.dart';
import 'widgets/hold_to_exit_button.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioServiceProvider).switchTrack(BgmTrack.home);
      final settings = ref.read(settingsServiceProvider);
      if (!settings.hasCompletedOnboarding) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const ChildOnboardingDialog(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final modulesAsync = ref.watch(modulesProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(
            imagePath: 'assets/images/home_hub_bg.png',
            scaleFactor: 1.15,
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 40.0, bottom: 8.0),
                  child: _AnimatedTitle(context),
                ),
                _AnimatedSubtitle(context),
                const SizedBox(height: 16),
                _AnimatedWelcomeGreeting(context, ref),
                const SizedBox(height: 32),
                
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        _SectionHeader(context, 'Choose a game'),
                        Expanded(
                          child: modulesAsync.when(
                            data: (modules) {
                              return GridView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.85,
                                  crossAxisSpacing: 30,
                                  mainAxisSpacing: 30,
                                ),
                                itemCount: modules.length,
                                itemBuilder: (context, index) {
                                  return ActivityCard(module: modules[index]);
                                },
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (error, stack) => Center(child: Text('Error loading modules: $error')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Hold to Exit Button in the bottom left corner
          const SafeArea(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: HoldToExitButton(),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }
}

// ── Continuous title: each letter bobs in a slow staggered wave ──────────────
Widget _AnimatedTitle(BuildContext context) {
  return PremiumAnimatedText(
    text: 'True Touch',
    style: Theme.of(context).textTheme.displayLarge,
    animationType: AnimationType.bobbing,
  );
}

// ── Continuous subtitle: gentle float + shimmer loop ─────────────────────────
Widget _AnimatedSubtitle(BuildContext context) {
  return PremiumAnimatedText(
    text: 'Safe Learning Playroom',
    style: Theme.of(context).textTheme.titleLarge,
    animateCharacters: false,
    animationType: AnimationType.bobbing,
    bobAmount: 3.0,
  );
}

Widget _AnimatedWelcomeGreeting(BuildContext context, WidgetRef ref) {
  final name = ref.watch(settingsServiceProvider).childName;
  if (name.trim().isEmpty) return const SizedBox.shrink();

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
    ),
    child: PremiumAnimatedText(
      text: 'Welcome, $name',
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: Color(0xFFFFCC4D), // Golden Sunbeam
        letterSpacing: 0.5,
        shadows: [
          Shadow(color: Colors.black26, offset: Offset(0, 1), blurRadius: 4),
        ],
      ),
      animationType: AnimationType.none, // Just shimmer and staggered entrance
    ),
  )
      .animate()
      .fadeIn(duration: 800.ms)
      .slideY(begin: 0.2, end: 0, duration: 800.ms, curve: Curves.easeOutBack);
}

Widget _SectionHeader(BuildContext context, String label) {
  return PremiumAnimatedText(
    text: label,
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: Color(0xFFFFCC4D), // Golden Sunbeam
      letterSpacing: 1.1,
      shadows: [
        Shadow(color: Colors.black26, offset: Offset(0, 1), blurRadius: 2),
      ],
    ),
    animateCharacters: false,
    animationType: AnimationType.none,
  );
}
