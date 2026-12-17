import 'package:just_audio/just_audio.dart';
import 'settings_service.dart';

/// Fixed-size ring-buffer polyphonic audio pool powered by `just_audio`.
///
/// Allows simultaneous multi-touch chords and rapid continuous taps to overlap
/// naturally without cutting off previously triggered notes.
class PolyphonicAudioPool {
  final SettingsService _settings;
  final List<AudioPlayer> _players;
  int _nextIndex = 0;
  bool _disposed = false;

  PolyphonicAudioPool(this._settings, {int voiceCount = 8})
      : _players = List<AudioPlayer>.generate(voiceCount, (_) => AudioPlayer());

  /// Number of concurrent voices available in this pool.
  int get voiceCount => _players.length;

  /// Plays [assetPath] on the next available voice in the ring buffer.
  Future<void> playAsset(
    String assetPath, {
    double volumeMultiplier = 1.0,
  }) async {
    if (_disposed || !_settings.isSoundEnabled) return;
    final player = _players[_nextIndex];
    _nextIndex = (_nextIndex + 1) % _players.length;

    try {
      final vol = (_settings.voiceVolume * volumeMultiplier).clamp(0.0, 1.0);
      await player.setVolume(vol);
      await player.setAsset(assetPath);
      await player.seek(Duration.zero);
      if (_disposed) return;
      await player.play();
    } catch (_) {
      // Ignore asset/disposal race errors during rapid toddler taps
    }
  }

  /// Stops all currently sounding voices immediately.
  Future<void> stopAll() async {
    for (final player in _players) {
      try {
        await player.stop();
      } catch (_) {}
    }
  }

  /// Releases all underlying `just_audio` players.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final player in _players) {
      try {
        player.dispose();
      } catch (_) {}
    }
  }
}
