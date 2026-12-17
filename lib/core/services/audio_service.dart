import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'settings_service.dart';
import 'voice_engine.dart';

/// Which screen's BGM should be playing
enum BgmTrack {
  home,
  boardBook,
  soundMatch,
  bubblePop,
  starrySky,
  musicalRaindrops,
  babyPiano,
  none,
}

class AudioService {
  final SettingsService _settings;
  final VoiceEngine? _voiceEngine;

  // Single BGM player + optional ambient layer player
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _ambientPlayer = AudioPlayer();

  // SFX players
  final AudioPlayer _voicePlayer = AudioPlayer();
  final AudioPlayer _soundPlayer = AudioPlayer();

  BgmTrack _currentTrack = BgmTrack.none;
  bool _isCardSequencePlaying = false;
  bool _initialized = false;
  bool _isInBackground = false;
  bool _pausedByLifecycle = false;
  int _fadeToken = 0;

  // Fade parameters (Sound Match BGM is scaled to 10%, Starry Sky to 40%)
  double get _trackScale => switch (_currentTrack) {
        BgmTrack.soundMatch => 0.1,
        BgmTrack.starrySky => 0.4,
        BgmTrack.musicalRaindrops => 0.65,
        BgmTrack.babyPiano => 0.0,
        _ => 1.0,
      };
  double get _maxBgmVolume => _settings.musicVolume * _trackScale;
  double get _ambientScale => switch (_currentTrack) {
        BgmTrack.starrySky => 0.85,
        BgmTrack.musicalRaindrops => 0.15,
        _ => 0.0,
      };
  double get _maxAmbientVolume => _settings.musicVolume * _ambientScale;
  static const Duration _fadeDuration = Duration(milliseconds: 800);
  static const int _fadeSteps = 20;

  static const Map<BgmTrack, String> _trackAssets = {
    BgmTrack.home: 'assets/audio/home_bgm.mp3',
    BgmTrack.boardBook: 'assets/audio/boardbook_bgm.mp3',
    BgmTrack.soundMatch: 'assets/audio/sound_match_bgm.mp3',
    BgmTrack.bubblePop: 'assets/audio/home_bgm.mp3', // Reusing home bgm if no specific bubble pop bgm is provided
    BgmTrack.starrySky: 'assets/audio/starry_sky/night_ambience.mp3',
    BgmTrack.musicalRaindrops: 'assets/audio/musical_raindrops/rain_piano_bgm.mp3',
  };

  static const Map<BgmTrack, String> _trackAmbientAssets = {
    BgmTrack.starrySky: 'assets/audio/starry_sky/night_ambient_sfx.mp3',
    BgmTrack.musicalRaindrops: 'assets/audio/musical_raindrops/soft_rain_ambience.wav',
  };

  AudioService(this._settings, [this._voiceEngine]) {
    _init();
  }

  Future<void> _init() async {
    // Defer so platform channels are ready
    await Future.delayed(const Duration(milliseconds: 400));
    await _bgmPlayer.setLoopMode(LoopMode.all);
    await _bgmPlayer.setVolume(0);
    await _ambientPlayer.setLoopMode(LoopMode.all);
    await _ambientPlayer.setVolume(0);
    _initialized = true;
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Switch to the BGM track for the given screen.
  /// Stops any current track immediately, then fades the new one in.
  Future<void> switchTrack(BgmTrack track) async {
    if (!_initialized) await Future.delayed(const Duration(milliseconds: 600));
    if (!_settings.isMusicEnabled && track != BgmTrack.none) return;
    if (track == _currentTrack) return;

    _currentTrack = track;

    if (_isInBackground) {
      _fadeToken++;
      await _bgmPlayer.stop();
      await _ambientPlayer.stop();
      _pausedByLifecycle = track != BgmTrack.none && _settings.isMusicEnabled;
      return;
    }

    // Fade out whatever is currently playing, then stop
    await _fadeOut();
    if (_isInBackground) return;

    if (track == BgmTrack.none) return;

    final asset = _trackAssets[track]!;
    final ambientAsset = _trackAmbientAssets[track];
    try {
      await _bgmPlayer.setAsset(asset);
      if (ambientAsset != null) {
        await _ambientPlayer.setAsset(ambientAsset);
      }
      if (_isInBackground) {
        _pausedByLifecycle = _settings.isMusicEnabled;
        return;
      }
      await _bgmPlayer.seek(Duration.zero);
      _bgmPlayer.play(); // fire-and-forget loop
      if (ambientAsset != null) {
        await _ambientPlayer.seek(Duration.zero);
        _ambientPlayer.play(); // fire-and-forget loop
      }
      await _fadeIn();
    } catch (_) {
      // Asset missing — ignore silently
    }
  }

  /// Called when parent toggles BGM on/off from settings.
  void updateBgmState(bool enabled) {
    if (enabled) {
      if (_isInBackground) {
        _pausedByLifecycle = true;
        return;
      }
      final track = _currentTrack;
      _currentTrack = BgmTrack.none; // force re-arm
      switchTrack(track == BgmTrack.none ? BgmTrack.home : track);
    } else {
      _pausedByLifecycle = false;
      if (_isInBackground) {
        _fadeToken++;
        _bgmPlayer.stop();
        _ambientPlayer.stop();
      } else {
        _fadeOut(); // graceful fade out
      }
    }
  }

  /// Pauses background music and stops active SFX/TTS when the app goes to background.
  Future<void> pauseForBackground() async {
    if (_isInBackground) return;
    _isInBackground = true;
    _fadeToken++;

    cancelSequence();
    _voiceEngine?.stop();

    if (_currentTrack != BgmTrack.none && _settings.isMusicEnabled) {
      _pausedByLifecycle = true;
      await _bgmPlayer.pause();
      if (_ambientPlayer.playing) {
        await _ambientPlayer.pause();
      }
    }
  }

  /// Resumes background music when the app returns to the foreground.
  Future<void> resumeFromBackground() async {
    if (!_isInBackground) return;
    _isInBackground = false;

    if (!_pausedByLifecycle) return;
    _pausedByLifecycle = false;

    if (!_settings.isMusicEnabled || _currentTrack == BgmTrack.none) return;

    if (_bgmPlayer.processingState == ProcessingState.idle) {
      final track = _currentTrack;
      _currentTrack = BgmTrack.none;
      await switchTrack(track);
      return;
    }

    await _bgmPlayer.setVolume(0);
    _bgmPlayer.play(); // fire-and-forget loop
    if (_trackAmbientAssets.containsKey(_currentTrack) &&
        _ambientPlayer.processingState != ProcessingState.idle) {
      await _ambientPlayer.setVolume(0);
      _ambientPlayer.play();
    }
    await _fadeIn();
  }

  /// Called when parent changes BGM volume slider.
  void updateBgmVolume(double volume) {
    if (_bgmPlayer.playing) {
      _bgmPlayer.setVolume((volume * _trackScale).clamp(0.0, 1.0));
    }
    if (_ambientPlayer.playing) {
      _ambientPlayer.setVolume((volume * _ambientScale).clamp(0.0, 1.0));
    }
  }

  bool get isInteractionLocked => _isCardSequencePlaying;

  /// Cancels any in-progress card audio sequence immediately.
  void cancelSequence() {
    _voicePlayer.stop();
    _soundPlayer.stop();
    _isCardSequencePlaying = false;
  }

  // ── Card Sequence ─────────────────────────────────────────────────────────

  Future<void> playTtsCardSequence({
    required String itemName,
    required String? soundPath,
  }) async {
    if (!_settings.isSoundEnabled || _isCardSequencePlaying) return;
    _isCardSequencePlaying = true;

    try {
      // 1. Speak Item Name once via VoiceEngine
      await _voiceEngine?.speak(itemName);

      // 2. Play Action Sound via Just Audio
      if (soundPath != null && soundPath.isNotEmpty) {
        final vol = _settings.voiceVolume;
        await _soundPlayer.setVolume(vol);
        await _soundPlayer.setAsset(soundPath);
        await _soundPlayer.seek(Duration.zero);
        await _soundPlayer.play();
        try {
          await _awaitPlayback(_soundPlayer);
        } catch (_) {}
      }
    } catch (_) {
      // Swallow
    } finally {
      _isCardSequencePlaying = false;
    }
  }

  /// Plays a one-off sound effect (e.g. trophy, button click).
  Future<void> playSound(String assetPath) async {
    if (!_settings.isSoundEnabled) return;
    try {
      final vol = _settings.voiceVolume;
      // Use sound player for one-offs
      await _soundPlayer.setVolume(vol);
      await _soundPlayer.setAsset(assetPath);
      await _soundPlayer.seek(Duration.zero);
      await _soundPlayer.play();
    } catch (_) {
      // Ignore errors
    }
  }

  /// Plays a random balloon pop sound.
  Future<void> playRandomPopSound() async {
    if (!_settings.isSoundEnabled) return;
    try {
      final int randIndex = DateTime.now().millisecondsSinceEpoch % 4 + 1; // 1 to 4
      final String assetPath = 'assets/audio/balloon_pop/pop$randIndex.mp3';
      
      final vol = _settings.voiceVolume;
      await _soundPlayer.setVolume(vol);
      await _soundPlayer.setAsset(assetPath);
      await _soundPlayer.seek(Duration.zero);
      await _soundPlayer.play();
      try {
        await _awaitPlayback(_soundPlayer);
      } catch (_) {}
    } catch (_) {
      // Ignore errors
    }
  }

  /// Plays a random soothing pentatonic chime for Starry Sky taps.
  Future<void> playRandomChimeSound() async {
    if (!_settings.isSoundEnabled) return;
    try {
      final int randIndex = DateTime.now().millisecondsSinceEpoch % 5 + 1;
      final String assetPath = 'assets/audio/starry_sky/chime$randIndex.wav';
      final vol = _settings.voiceVolume.clamp(0.0, 1.0);
      await _soundPlayer.setVolume(vol);
      await _soundPlayer.setAsset(assetPath);
      await _soundPlayer.seek(Duration.zero);
      await _soundPlayer.play();
      try {
        await _awaitPlayback(_soundPlayer);
      } catch (_) {}
    } catch (_) {}
  }

  void dispose() {
    _bgmPlayer.dispose();
    _ambientPlayer.dispose();
    _voicePlayer.dispose();
    _soundPlayer.dispose();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  Future<void> _fadeOut() async {
    final token = ++_fadeToken;
    final startVol = _bgmPlayer.volume;
    final startAmbientVol = _ambientPlayer.volume;
    if (startVol <= 0 && startAmbientVol <= 0) {
      await _bgmPlayer.stop();
      await _ambientPlayer.stop();
      return;
    }
    final stepMs = _fadeDuration.inMilliseconds ~/ _fadeSteps;
    for (int i = _fadeSteps - 1; i >= 0; i--) {
      await Future.delayed(Duration(milliseconds: stepMs));
      if (token != _fadeToken) return;
      await _bgmPlayer.setVolume((startVol * i / _fadeSteps).clamp(0, 1.0));
      if (startAmbientVol > 0) {
        await _ambientPlayer.setVolume((startAmbientVol * i / _fadeSteps).clamp(0, 1.0));
      }
    }
    if (token != _fadeToken) return;
    await _bgmPlayer.stop();
    await _ambientPlayer.stop();
  }

  Future<void> _fadeIn() async {
    final token = ++_fadeToken;
    final targetVol = _maxBgmVolume;
    final targetAmbientVol = _maxAmbientVolume;
    final stepMs = _fadeDuration.inMilliseconds ~/ _fadeSteps;
    for (int i = 1; i <= _fadeSteps; i++) {
      await Future.delayed(Duration(milliseconds: stepMs));
      if (token != _fadeToken) return;
      await _bgmPlayer.setVolume((targetVol * i / _fadeSteps).clamp(0, 1.0));
      if (targetAmbientVol > 0) {
        await _ambientPlayer.setVolume((targetAmbientVol * i / _fadeSteps).clamp(0, 1.0));
      }
    }
  }

  Future<void> _awaitPlayback(AudioPlayer player) async {
    await player.playerStateStream
        .firstWhere((s) => s.processingState == ProcessingState.completed)
        .timeout(
          const Duration(seconds: 8),
          onTimeout: () => throw TimeoutException('Audio timeout'),
        );
  }
}
