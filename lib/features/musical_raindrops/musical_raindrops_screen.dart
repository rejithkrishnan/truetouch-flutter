import 'dart:async';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/localization_service.dart';
import '../../core/services/polyphonic_audio_pool.dart';
import '../../core/services/voice_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/premium_animated_text.dart';
import 'game/musical_raindrops_game.dart';
import 'models/raindrop_note.dart';
import 'providers/musical_raindrops_provider.dart';

class MusicalRaindropsScreen extends ConsumerStatefulWidget {
  const MusicalRaindropsScreen({super.key});

  @override
  ConsumerState<MusicalRaindropsScreen> createState() =>
      _MusicalRaindropsScreenState();
}

class _MusicalRaindropsScreenState
    extends ConsumerState<MusicalRaindropsScreen> {
  late final AudioService _audio;
  late final VoiceEngine _voice;
  late final PolyphonicAudioPool _pool;
  late final HapticService _haptics;
  late final MusicalRaindropsGame _game;

  Timer? _voiceDebounceTimer;
  Timer? _labelHideTimer;
  int _tapSequenceId = 0;
  int _countCycle = 0;
  String? _activeLabel;
  Color _activeLabelColor = AppColors.goldenSunbeam;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    _voice = ref.read(voiceEngineProvider);
    _pool = ref.read(polyphonicAudioPoolProvider);
    _haptics = ref.read(hapticServiceProvider);
    final settings = ref.read(settingsServiceProvider);

    _game = MusicalRaindropsGame(
      maxDrops: settings.raindropsMaxDrops,
      speedMultiplier: settings.raindropsSpeed,
      onEmptySkyTap: () {
        if (!mounted) return;
        _haptics.lightImpact();
      },
      onPondHit: (_) {
        if (!mounted) return;
        _pool.playAsset(kPondPlopAsset, volumeMultiplier: 0.35);
      },
      onDropTap: (RaindropNote note) {
        if (!mounted) return;
        _haptics.heavyImpact();
        _pool.playAsset(note.assetPath);
        ref.read(musicalRaindropsScoreProvider.notifier).state++;

        final currentSettings = ref.read(settingsServiceProvider);
        final mode = currentSettings.raindropsVoiceMode;
        final langCode = ref.read(appLanguageProvider);
        final seq = ++_tapSequenceId;

        String? spokenText;
        String displayLabel = note.solfege;

        if (mode == 'color') {
          final colorName = LocalizationService.instance.colorName(
            note.colorId,
            note.colorFallback,
            langCode,
          );
          spokenText = colorName;
          displayLabel = colorName;
        } else if (mode == 'count') {
          _countCycle = (_countCycle % 10) + 1;
          spokenText = '$_countCycle';
          displayLabel = '$_countCycle';
        }

        setState(() {
          _activeLabel = displayLabel;
          _activeLabelColor = note.color;
        });

        _labelHideTimer?.cancel();
        _labelHideTimer = Timer(const Duration(milliseconds: 1100), () {
          if (mounted && seq == _tapSequenceId) {
            setState(() => _activeLabel = null);
          }
        });

        if (spokenText != null) {
          _voiceDebounceTimer?.cancel();
          _voiceDebounceTimer = Timer(const Duration(milliseconds: 320), () {
            if (!mounted || seq != _tapSequenceId) return;
            _voice.stop();
            _voice.speak(
              spokenText!,
              volume: 0.72,
              pitch: 1.0,
              rate: 0.38,
            );
          });
        }
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentSettings = ref.read(settingsServiceProvider);
      _audio.switchTrack(
        currentSettings.raindropsAmbientRain
            ? BgmTrack.musicalRaindrops
            : BgmTrack.none,
      );
      final langCode = ref.read(appLanguageProvider);
      final intro = LocalizationService.instance.phrase(
        'musical_raindrops_intro',
        langCode,
        fallback: 'Tap the musical raindrops!',
      );
      _voice.speak(
        intro,
        volume: 0.65,
        pitch: 0.96,
        rate: 0.36,
      );
    });
  }

  @override
  void dispose() {
    _voiceDebounceTimer?.cancel();
    _labelHideTimer?.cancel();
    _voice.stop();
    _audio.cancelSequence();
    _pool.stopAll();
    _audio.switchTrack(BgmTrack.home);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final score = ref.watch(musicalRaindropsScoreProvider);

    ref.listen<int>(musicalRaindropsSettingsVersionProvider, (_, __) {
      final settings = ref.read(settingsServiceProvider);
      _game.updateSettings(
        maxDrops: settings.raindropsMaxDrops,
        speedMultiplier: settings.raindropsSpeed,
      );
      _audio.switchTrack(
        settings.raindropsAmbientRain
            ? BgmTrack.musicalRaindrops
            : BgmTrack.none,
      );
    });

    return Scaffold(
      backgroundColor: const Color(0xFF16223F),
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
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  width: 1,
                                ),
                              ),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.home_rounded,
                                  size: 34,
                                  color: AppColors.goldenSunbeam,
                                ),
                                onPressed: () => context.pop(),
                              ),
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
                                text: 'Notes: $score',
                                style: const TextStyle(
                                  fontSize: 24,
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
                        duration: const Duration(milliseconds: 200),
                        child: _activeLabel == null
                            ? const SizedBox.shrink()
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      _activeLabelColor.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _activeLabelColor
                                          .withValues(alpha: 0.45),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _activeLabel!,
                                  style: const TextStyle(
                                    color: Color(0xFF16223F),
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
