import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trutouch/core/services/settings_service.dart';
import 'package:trutouch/features/baby_piano/game/components/piano_key_component.dart';
import 'package:trutouch/features/baby_piano/models/piano_mode.dart';
import 'package:trutouch/features/musical_raindrops/game/components/spring_pond_component.dart';
import 'package:trutouch/features/musical_raindrops/models/raindrop_note.dart';

void main() {
  group('Musical Raindrops (TT-13)', () {
    test('RaindropNote maps 6 pentatonic notes to distinct Nursery colors', () {
      expect(RaindropNote.values.length, 6);
      final colors = RaindropNote.values.map((n) => n.color).toSet();
      expect(colors.length, 6);
      for (final note in RaindropNote.values) {
        expect(note.assetPath, startsWith('assets/audio/musical_raindrops/'));
      }
    });

    test('SpringPondComponent wave simulation displaces and damps cleanly', () {
      final pond = SpringPondComponent();
      pond.updateViewport(Vector2(400, 800));
      pond.splashAt(200, 18.0);
      pond.update(1 / 60);

      final initialPeak = pond.waveHeights.map((h) => h.abs()).reduce((a, b) => a > b ? a : b);
      expect(initialPeak, greaterThan(0.0));

      for (int i = 0; i < 180; i++) {
        pond.update(1 / 60);
      }

      for (final h in pond.waveHeights) {
        expect(h.isNaN, isFalse);
        expect(h.isInfinite, isFalse);
        expect(h.abs(), lessThan(initialPeak));
      }
    });
  });

  group('Baby Piano (TT-7)', () {
    test('buildPianoKeys produces 8 keys for every mode and scale', () {
      for (final mode in PianoInstrumentMode.values) {
        final pentatonicKeys = buildPianoKeys(mode: mode, pentatonic: true);
        final majorKeys = buildPianoKeys(mode: mode, pentatonic: false);
        expect(pentatonicKeys.length, 8);
        expect(majorKeys.length, 8);
      }
    });

    test('PianoKeyComponent spring-damper converges smoothly on press and release', () {
      final keys = buildPianoKeys(mode: PianoInstrumentMode.piano, pentatonic: true);
      final key = PianoKeyComponent(
        spec: keys.first,
        mode: PianoInstrumentMode.piano,
        showNoteLabels: true,
      );

      key.triggerPress();
      for (int i = 0; i < 60; i++) {
        key.stepSpring(1 / 60);
      }
      expect(key.pressDepth, closeTo(1.0, 0.05));

      key.releasePress();
      for (int i = 0; i < 90; i++) {
        key.stepSpring(1 / 60);
      }
      expect(key.pressDepth, closeTo(0.0, 0.05));
    });
  });

  group('SettingsService TT-13 & TT-7 persistence', () {
    test('persists Musical Raindrops and Baby Piano settings', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.raindropsVoiceMode, 'music');
      expect(settings.raindropsMaxDrops, 6);
      expect(settings.raindropsSpeed, 1.0);
      expect(settings.raindropsAmbientRain, isTrue);

      await settings.setRaindropsVoiceMode('color');
      await settings.setRaindropsMaxDrops(8);
      await settings.setRaindropsSpeed(1.25);
      await settings.setRaindropsAmbientRain(false);

      expect(settings.raindropsVoiceMode, 'color');
      expect(settings.raindropsMaxDrops, 8);
      expect(settings.raindropsSpeed, 1.25);
      expect(settings.raindropsAmbientRain, isFalse);

      expect(settings.babyPianoPentatonic, isTrue);
      expect(settings.babyPianoShowLabels, isFalse);
      expect(settings.babyPianoSpeakAnimals, isTrue);
      expect(settings.babyPianoDefaultMode, 'piano');

      await settings.setBabyPianoPentatonic(false);
      await settings.setBabyPianoShowLabels(true);
      await settings.setBabyPianoSpeakAnimals(false);
      await settings.setBabyPianoDefaultMode('animals');

      expect(settings.babyPianoPentatonic, isFalse);
      expect(settings.babyPianoShowLabels, isTrue);
      expect(settings.babyPianoSpeakAnimals, isFalse);
      expect(settings.babyPianoDefaultMode, 'animals');
    });
  });
}
