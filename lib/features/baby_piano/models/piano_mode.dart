import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Play modes supported by the Baby Piano / Sound Board module.
enum PianoInstrumentMode {
  piano,
  xylophone,
  animals;

  String get key => name;

  String get label => switch (this) {
    PianoInstrumentMode.piano => 'Piano',
    PianoInstrumentMode.xylophone => 'Xylophone',
    PianoInstrumentMode.animals => 'Animals',
  };

  String get emoji => switch (this) {
    PianoInstrumentMode.piano => '🎹',
    PianoInstrumentMode.xylophone => '🎶',
    PianoInstrumentMode.animals => '🐾',
  };

  static PianoInstrumentMode fromKey(String key) {
    return PianoInstrumentMode.values.firstWhere(
      (mode) => mode.key == key,
      orElse: () => PianoInstrumentMode.piano,
    );
  }
}

/// Immutable specification for a single key on the 8-key Baby Piano.
class PianoKeySpec {
  final int index;
  final Color color;
  final String noteLabel;
  final String audioAsset;
  final String? animalId;
  final String? animalFallbackName;
  final String? emoji;

  const PianoKeySpec({
    required this.index,
    required this.color,
    required this.noteLabel,
    required this.audioAsset,
    this.animalId,
    this.animalFallbackName,
    this.emoji,
  });
}

/// Approved 8-key Nursery Palette colors.
const List<Color> babyPianoKeyColors = [
  AppColors.softCoral,
  AppColors.softPeach,
  AppColors.goldenSunbeam,
  AppColors.softMint,
  AppColors.softSky,
  AppColors.softLavender,
  Color(0xFFFF8F8F),
  Color(0xFF9BE7B8),
];

const List<({String label, String wav})> _pentatonicNotes = [
  (label: 'C4', wav: 'c4'),
  (label: 'D4', wav: 'd4'),
  (label: 'E4', wav: 'e4'),
  (label: 'G4', wav: 'g4'),
  (label: 'A4', wav: 'a4'),
  (label: 'C5', wav: 'c5'),
  (label: 'D5', wav: 'd4'),
  (label: 'E5', wav: 'e4'),
];

const List<({String label, String wav})> _cMajorNotes = [
  (label: 'C4', wav: 'c4'),
  (label: 'D4', wav: 'd4'),
  (label: 'E4', wav: 'e4'),
  (label: 'F4', wav: 'f4'),
  (label: 'G4', wav: 'g4'),
  (label: 'A4', wav: 'a4'),
  (label: 'B4', wav: 'b4'),
  (label: 'C5', wav: 'c5'),
];

const List<({String id, String name, String emoji})> _animalOrchestra = [
  (id: 'cat', name: 'Cat', emoji: '🐱'),
  (id: 'dog', name: 'Dog', emoji: '🐶'),
  (id: 'cow', name: 'Cow', emoji: '🐮'),
  (id: 'bird', name: 'Bird', emoji: '🐦'),
  (id: 'elephant', name: 'Elephant', emoji: '🐘'),
  (id: 'lion', name: 'Lion', emoji: '🦁'),
  (id: 'bear', name: 'Bear', emoji: '🐻'),
  (id: 'chicken', name: 'Chicken', emoji: '🐔'),
];

/// Builds the 8 key specifications for the given [mode] and [pentatonic] setting.
List<PianoKeySpec> buildPianoKeys({
  required PianoInstrumentMode mode,
  required bool pentatonic,
}) {
  if (mode == PianoInstrumentMode.animals) {
    return List<PianoKeySpec>.generate(8, (i) {
      final animal = _animalOrchestra[i];
      return PianoKeySpec(
        index: i,
        color: babyPianoKeyColors[i],
        noteLabel: animal.name,
        audioAsset: 'assets/modules/board_book/audio/sounds/${animal.id}.mp3',
        animalId: animal.id,
        animalFallbackName: animal.name,
        emoji: animal.emoji,
      );
    });
  }

  final notes = pentatonic ? _pentatonicNotes : _cMajorNotes;
  final folder = mode == PianoInstrumentMode.xylophone ? 'xylophone' : 'piano';

  return List<PianoKeySpec>.generate(8, (i) {
    final note = notes[i];
    return PianoKeySpec(
      index: i,
      color: babyPianoKeyColors[i],
      noteLabel: note.label,
      audioAsset: 'assets/audio/baby_piano/$folder/${note.wav}.wav',
    );
  });
}
