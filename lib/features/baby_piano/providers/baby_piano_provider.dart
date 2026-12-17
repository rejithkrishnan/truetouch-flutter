import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../models/piano_mode.dart';

/// Active instrument mode for the Baby Piano session.
final babyPianoModeProvider =
    StateProvider.autoDispose<PianoInstrumentMode>((ref) {
  final settings = ref.read(settingsServiceProvider);
  return PianoInstrumentMode.fromKey(settings.babyPianoDefaultMode);
});

/// Bumped whenever Baby Piano settings change so an active game refreshes live.
final babyPianoSettingsVersionProvider = StateProvider<int>((ref) => 0);
