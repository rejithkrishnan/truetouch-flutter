import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Asset path for the soft water plop when a raindrop reaches the pond.
const String kPondPlopAsset = 'assets/audio/musical_raindrops/pond_plop.mp3';

/// C-major pentatonic notes mapped to approved Nursery Palette colors.
enum RaindropNote {
  c4(
    noteLabel: 'C4',
    solfege: 'Do',
    color: AppColors.softCoral,
    assetPath: 'assets/audio/musical_raindrops/rain_c4.wav',
    colorId: 'red',
    colorFallback: 'Red',
  ),
  d4(
    noteLabel: 'D4',
    solfege: 'Re',
    color: AppColors.softPeach,
    assetPath: 'assets/audio/musical_raindrops/rain_d4.wav',
    colorId: 'orange',
    colorFallback: 'Orange',
  ),
  e4(
    noteLabel: 'E4',
    solfege: 'Mi',
    color: AppColors.goldenSunbeam,
    assetPath: 'assets/audio/musical_raindrops/rain_e4.wav',
    colorId: 'yellow',
    colorFallback: 'Yellow',
  ),
  g4(
    noteLabel: 'G4',
    solfege: 'Sol',
    color: AppColors.softMint,
    assetPath: 'assets/audio/musical_raindrops/rain_g4.wav',
    colorId: 'green',
    colorFallback: 'Green',
  ),
  a4(
    noteLabel: 'A4',
    solfege: 'La',
    color: AppColors.softSky,
    assetPath: 'assets/audio/musical_raindrops/rain_a4.wav',
    colorId: 'blue',
    colorFallback: 'Blue',
  ),
  c5(
    noteLabel: 'C5',
    solfege: 'Do',
    color: AppColors.softLavender,
    assetPath: 'assets/audio/musical_raindrops/rain_c5.wav',
    colorId: 'purple',
    colorFallback: 'Purple',
  );

  final String noteLabel;
  final String solfege;
  final Color color;
  final String assetPath;
  final String colorId;
  final String colorFallback;

  const RaindropNote({
    required this.noteLabel,
    required this.solfege,
    required this.color,
    required this.assetPath,
    required this.colorId,
    required this.colorFallback,
  });
}
