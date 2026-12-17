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
import 'game/baby_piano_game.dart';
import 'models/piano_mode.dart';
import 'providers/baby_piano_provider.dart';

class BabyPianoScreen extends ConsumerStatefulWidget {
  const BabyPianoScreen({super.key});

  @override
  ConsumerState<BabyPianoScreen> createState() => _BabyPianoScreenState();
}

class _BabyPianoScreenState extends ConsumerState<BabyPianoScreen> {
  late final AudioService _audio;
  late final VoiceEngine _voice;
  late final PolyphonicAudioPool _pool;
  late final HapticService _haptics;
  late BabyPianoGame _game;

  int _tapSequenceId = 0;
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
    final initialMode =
        PianoInstrumentMode.fromKey(settings.babyPianoDefaultMode);

    _game = BabyPianoGame(
      mode: initialMode,
      pentatonic: settings.babyPianoPentatonic,
      showNoteLabels: settings.babyPianoShowLabels,
      onKeyPressed: _handleKeyPressed,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _audio.switchTrack(BgmTrack.babyPiano);
      final langCode = ref.read(appLanguageProvider);
      final intro = LocalizationService.instance.phrase(
        'baby_piano_intro',
        langCode,
        fallback: 'Tap the keys to play music!',
      );
      _voice.speak(intro);
    });
  }

  @override
  void dispose() {
    _voice.stop();
    _audio.cancelSequence();
    _audio.switchTrack(BgmTrack.home);
    _pool.stopAll();
    super.dispose();
  }

  Future<void> _handleKeyPressed(PianoKeySpec spec) async {
    _haptics.heavyImpact();

    final mode = ref.read(babyPianoModeProvider);
    if (mode != PianoInstrumentMode.animals) {
      _pool.playAsset(spec.audioAsset);
      return;
    }

    final settings = ref.read(settingsServiceProvider);
    final langCode = ref.read(appLanguageProvider);
    final animalName = LocalizationService.instance.itemName(
      spec.animalId ?? spec.noteLabel.toLowerCase(),
      spec.animalFallbackName ?? spec.noteLabel,
      langCode,
    );

    final currentSeq = ++_tapSequenceId;
    if (mounted) {
      setState(() {
        _activeLabel = '${spec.emoji ?? ''} $animalName'.trim();
        _activeLabelColor = spec.color;
      });
    }

    if (settings.babyPianoSpeakAnimals) {
      await _voice.stop();
      if (currentSeq != _tapSequenceId || !mounted) return;
      await _voice.speak(animalName);
      if (currentSeq == _tapSequenceId && mounted) {
        await _pool.playAsset(spec.audioAsset);
      }
    } else {
      await _pool.playAsset(spec.audioAsset);
    }

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted && currentSeq == _tapSequenceId) {
        setState(() => _activeLabel = null);
      }
    });
  }

  void _selectMode(PianoInstrumentMode mode) {
    _haptics.lightImpact();
    _voice.stop();
    ref.read(babyPianoModeProvider.notifier).state = mode;
    _game.updateConfiguration(mode: mode);
    if (mounted) {
      setState(() => _activeLabel = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeMode = ref.watch(babyPianoModeProvider);

    ref.listen<int>(babyPianoSettingsVersionProvider, (_, __) {
      final settings = ref.read(settingsServiceProvider);
      _game.updateConfiguration(
        pentatonic: settings.babyPianoPentatonic,
        showNoteLabels: settings.babyPianoShowLabels,
      );
    });

    return Scaffold(
      backgroundColor: AppColors.splash,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameWidget(game: _game),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 12.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _GlassBackButton(onPressed: () => context.pop()),
                        _GlassModeSelector(
                          activeMode: activeMode,
                          onSelect: _selectMode,
                        ),
                      ],
                    ),
                  ),
                  AnimatedOpacity(
                    opacity: _activeLabel != null ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 180),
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
                                  color: _activeLabelColor.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: PremiumAnimatedText(
                              text: _activeLabel!,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                              animationType: AnimationType.bobbing,
                            ),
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
}

class _GlassBackButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _GlassBackButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.45),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.home_rounded,
            size: 32,
            color: AppColors.titleText,
          ),
        ),
      ),
    );
  }
}

class _GlassModeSelector extends StatelessWidget {
  final PianoInstrumentMode activeMode;
  final void Function(PianoInstrumentMode mode) onSelect;

  const _GlassModeSelector({
    required this.activeMode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: PianoInstrumentMode.values.map((mode) {
          final isSelected = mode == activeMode;
          return GestureDetector(
            onTap: () => onSelect(mode),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.goldenSunbeam
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.goldenSunbeam.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(mode.emoji, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    mode.label,
                    style: TextStyle(
                      fontFamily: 'Quicksand',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : const Color(0xFF5D4037),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
