import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../models/piano_mode.dart';
import 'components/bouncing_character_component.dart';
import 'components/nursery_stage_backdrop_component.dart';
import 'components/piano_key_component.dart';
import 'components/piano_keyboard_component.dart';

/// Flutter Flame game for the TT-7 Baby Piano / Sound Board module.
class BabyPianoGame extends FlameGame with HasCollisionDetection {
  PianoInstrumentMode mode;
  bool pentatonic;
  bool showNoteLabels;
  final void Function(PianoKeySpec spec) onKeyPressed;

  static const int maxActiveBouncers = 12;

  final Random _random = Random();
  final List<BouncingCharacterComponent> _activeBouncers = [];

  late final NurseryStageBackdropComponent _backdrop;
  late final PianoKeyboardComponent _keyboard;

  BabyPianoGame({
    required this.mode,
    required this.pentatonic,
    required this.showNoteLabels,
    required this.onKeyPressed,
  });

  @override
  Color backgroundColor() => AppColors.splash;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _backdrop = NurseryStageBackdropComponent()..updateViewport(size);
    _keyboard = PianoKeyboardComponent(
      mode: mode,
      pentatonic: pentatonic,
      showNoteLabels: showNoteLabels,
      onKeyTriggered: _handleKeyTriggered,
    )..updateLayout(size);

    await addAll([_backdrop, _keyboard]);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      _backdrop.updateViewport(size);
      _keyboard.updateLayout(size);
      final stageTop = size.y * 0.08;
      final stageBottom = size.y * 0.44;
      for (final bouncer in _activeBouncers) {
        bouncer.updateStageBounds(
          width: size.x,
          top: stageTop,
          bottom: stageBottom,
        );
      }
    }
  }

  void updateConfiguration({
    PianoInstrumentMode? mode,
    bool? pentatonic,
    bool? showNoteLabels,
  }) {
    this.mode = mode ?? this.mode;
    this.pentatonic = pentatonic ?? this.pentatonic;
    this.showNoteLabels = showNoteLabels ?? this.showNoteLabels;

    if (isLoaded) {
      _keyboard.updateConfiguration(
        mode: this.mode,
        pentatonic: this.pentatonic,
        showNoteLabels: this.showNoteLabels,
      );
    }
  }

  void _handleKeyTriggered(PianoKeySpec spec, PianoKeyComponent keyComponent) {
    onKeyPressed(spec);
    _spawnBouncer(spec, keyComponent);
  }

  void _spawnBouncer(PianoKeySpec spec, PianoKeyComponent keyComponent) {
    _activeBouncers.removeWhere((b) => !b.isMounted && b.isRemoved);
    while (_activeBouncers.length >= maxActiveBouncers) {
      final oldest = _activeBouncers.removeAt(0);
      oldest.removeFromParent();
    }

    final stageTop = size.y * 0.08;
    final stageBottom = size.y * 0.44;
    final spawnX = (keyComponent.position.x + keyComponent.size.x * 0.5)
        .clamp(32.0, max(32.0, size.x - 32.0))
        .toDouble();
    final spawnY = max(stageTop + 30.0, stageBottom - 30.0);

    final bouncer = BouncingCharacterComponent.forKey(
      spec: spec,
      mode: mode,
      startPosition: Vector2(spawnX, spawnY),
      stageWidth: size.x,
      stageTop: stageTop,
      stageBottom: stageBottom,
      random: _random,
    );

    _activeBouncers.add(bouncer);
    add(bouncer);
  }
}
