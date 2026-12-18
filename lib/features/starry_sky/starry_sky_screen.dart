import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/localization_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/voice_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/hold_to_home_button.dart';
import '../../shared/widgets/premium_animated_text.dart';
import 'game/starry_sky_game.dart';
import 'models/sky_shape.dart';
import 'providers/starry_sky_provider.dart';

class StarrySkyScreen extends ConsumerStatefulWidget {
  const StarrySkyScreen({super.key});

  @override
  ConsumerState<StarrySkyScreen> createState() => _StarrySkyScreenState();
}

class _StarrySkyScreenState extends ConsumerState<StarrySkyScreen> {
  late final AudioService _audio;
  late final VoiceEngine _voice;
  late StarrySkyGame _game;
  int _tapSequenceId = 0;
  String? _activeLabel;
  Color _activeLabelColor = AppColors.goldenSunbeam;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    _voice = ref.read(voiceEngineProvider);
    final settings = ref.read(settingsServiceProvider);

    _game = StarrySkyGame(
      maxShapes: settings.starrySkyMaxShapes,
      speedMultiplier: settings.starrySkySpeed,
      inOrder: settings.starrySkyInOrder,
      onEmptySkyTap: () {
        if (!mounted) return;
        ref.read(hapticServiceProvider).lightImpact();
        _audio.playRandomChimeSound();
      },
      onShapePop: (SkyShapeSpec spec) async {
        ref.read(hapticServiceProvider).heavyImpact();
        ref.read(starrySkyScoreProvider.notifier).state++;

        final langCode = ref.read(appLanguageProvider);
        final speakMode = ref.read(settingsServiceProvider).starrySkySpeakMode;
        final String? label = switch (speakMode) {
          StarrySkySpeakMode.color => LocalizationService.instance.colorName(
              spec.colorToken.key,
              spec.colorToken.fallbackName,
              langCode,
            ),
          StarrySkySpeakMode.shape => LocalizationService.instance.shapeName(
              spec.shape.key,
              spec.shape.fallbackName,
              langCode,
            ),
          StarrySkySpeakMode.both => LocalizationService.instance.shapeLabel(
              spec.colorToken.key,
              spec.colorToken.fallbackName,
              spec.shape.key,
              spec.shape.fallbackName,
              langCode,
              includeColor: true,
            ),
          StarrySkySpeakMode.none => null,
        };

        final currentSeq = ++_tapSequenceId;
        if (mounted) {
          setState(() {
            _activeLabel = label;
            _activeLabelColor = spec.colorToken.color;
          });
        }

        _voice.stop();
        await _audio.playRandomChimeSound();

        if (label != null && currentSeq == _tapSequenceId && mounted) {
          await _voice.speak(
            label,
            volume: 0.62,
            pitch: 0.92,
            rate: 0.33,
          );
        }

        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted && currentSeq == _tapSequenceId) {
            setState(() => _activeLabel = null);
          }
        });
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audio.switchTrack(BgmTrack.starrySky);
      if (ref.read(settingsServiceProvider).starrySkySpeakMode ==
          StarrySkySpeakMode.none) {
        return;
      }
      final langCode = ref.read(appLanguageProvider);
      final intro = LocalizationService.instance.phrase(
        'starry_sky_intro',
        langCode,
        fallback: 'Tap the glowing shapes!',
      );
      _voice.speak(
        intro,
        volume: 0.62,
        pitch: 0.92,
        rate: 0.33,
      );
    });
  }

  @override
  void dispose() {
    _voice.stop();
    _audio.cancelSequence();
    _audio.switchTrack(BgmTrack.home);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final score = ref.watch(starrySkyScoreProvider);

    ref.listen<int>(starrySkySettingsVersionProvider, (_, __) {
      final settings = ref.read(settingsServiceProvider);
      _game.updateSettings(
        maxShapes: settings.starrySkyMaxShapes,
        speedMultiplier: settings.starrySkySpeed,
        inOrder: settings.starrySkyInOrder,
      );
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0C122B),
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameWidget(game: _game),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 16.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const HoldToHomeButton(
                              iconColor: AppColors.goldenSunbeam,
                              iconSize: 38,
                              glassmorphic: true,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  width: 1,
                                ),
                              ),
                              child: PremiumAnimatedText(
                                text: 'Score: $score',
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.goldenSunbeam,
                                ),
                                animationType: AnimationType.bobbing,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: _activeLabel != null ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 220),
                        child: _activeLabel == null
                            ? const SizedBox.shrink()
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _activeLabelColor.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _activeLabelColor.withValues(alpha: 0.45),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _activeLabel!,
                                  style: const TextStyle(
                                    color: Color(0xFF1F1D44),
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
