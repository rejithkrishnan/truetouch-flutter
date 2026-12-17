import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../models/piano_mode.dart';
import 'piano_key_component.dart';

/// Multi-touch & glissando-capable 8-key keyboard component.
///
/// Tracks active pointer IDs (`_pointerToKeyIndex`) so toddlers can press 3+
/// keys simultaneously (chords) AND slide fingers across keys (glissando)
/// triggering each key cleanly once per entry.
class PianoKeyboardComponent extends PositionComponent
    with TapCallbacks, DragCallbacks {
  PianoInstrumentMode mode;
  bool pentatonic;
  bool showNoteLabels;
  final void Function(PianoKeySpec spec, PianoKeyComponent keyComponent)
      onKeyTriggered;

  final List<PianoKeyComponent> _keys = [];
  final Map<int, int> _pointerToKeyIndex = {};

  static const double _horizontalPadding = 14.0;
  static const double _keyGap = 10.0;
  static const double _topPadding = 12.0;
  static const double _bottomPadding = 18.0;

  PianoKeyboardComponent({
    required this.mode,
    required this.pentatonic,
    required this.showNoteLabels,
    required this.onKeyTriggered,
  }) : super(priority: 1);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildKeys();
  }

  void _buildKeys() {
    final specs = buildPianoKeys(mode: mode, pentatonic: pentatonic);
    if (_keys.isEmpty) {
      for (final spec in specs) {
        final key = PianoKeyComponent(
          spec: spec,
          mode: mode,
          showNoteLabels: showNoteLabels,
        );
        _keys.add(key);
        add(key);
      }
    } else {
      for (int i = 0; i < specs.length && i < _keys.length; i++) {
        _keys[i].updateSpec(
          newSpec: specs[i],
          newMode: mode,
          newShowNoteLabels: showNoteLabels,
        );
      }
    }
    _layoutKeys();
  }

  void updateConfiguration({
    required PianoInstrumentMode mode,
    required bool pentatonic,
    required bool showNoteLabels,
  }) {
    this.mode = mode;
    this.pentatonic = pentatonic;
    this.showNoteLabels = showNoteLabels;
    _buildKeys();
  }

  void updateLayout(Vector2 viewportSize) {
    final top = viewportSize.y * 0.45;
    position = Vector2(0, top);
    size = Vector2(viewportSize.x, max(0.0, viewportSize.y - top));
    _layoutKeys();
  }

  void _layoutKeys() {
    if (_keys.isEmpty || size.x <= 0 || size.y <= 0) return;

    const count = 8;
    final usableWidth =
        max(0.0, size.x - _horizontalPadding * 2 - _keyGap * (count - 1));
    final keyWidth = usableWidth / count;
    final keyHeight = max(0.0, size.y - _topPadding - _bottomPadding);

    for (int i = 0; i < _keys.length; i++) {
      final x = _horizontalPadding + i * (keyWidth + _keyGap);
      _keys[i]
        ..position = Vector2(x, _topPadding)
        ..size = Vector2(keyWidth, keyHeight);
    }
  }

  int? _keyIndexAt(Vector2 localPos) {
    if (localPos.y < 0 || localPos.y > size.y) return null;
    for (int i = 0; i < _keys.length; i++) {
      final k = _keys[i];
      if (localPos.x >= k.position.x - _keyGap * 0.5 &&
          localPos.x <= k.position.x + k.size.x + _keyGap * 0.5) {
        return i;
      }
    }
    return null;
  }

  void _pressKeyForPointer(int pointerId, int keyIndex) {
    final prevIndex = _pointerToKeyIndex[pointerId];
    if (prevIndex == keyIndex) return;

    if (prevIndex != null) {
      _releaseKeyIfUnused(prevIndex, excludingPointerId: pointerId);
    }

    _pointerToKeyIndex[pointerId] = keyIndex;
    final key = _keys[keyIndex];
    key.triggerPress();
    onKeyTriggered(key.spec, key);
  }

  void _releasePointer(int pointerId) {
    final prevIndex = _pointerToKeyIndex.remove(pointerId);
    if (prevIndex != null) {
      _releaseKeyIfUnused(prevIndex);
    }
  }

  void _releaseKeyIfUnused(int keyIndex, {int? excludingPointerId}) {
    final stillHeld = _pointerToKeyIndex.entries.any(
      (e) => e.key != excludingPointerId && e.value == keyIndex,
    );
    if (!stillHeld && keyIndex >= 0 && keyIndex < _keys.length) {
      _keys[keyIndex].releasePress();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    final keyIndex = _keyIndexAt(event.localPosition);
    if (keyIndex != null) {
      _pressKeyForPointer(event.pointerId, keyIndex);
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    _releasePointer(event.pointerId);
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    _releasePointer(event.pointerId);
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    final keyIndex = _keyIndexAt(event.localPosition);
    if (keyIndex != null) {
      _pressKeyForPointer(event.pointerId, keyIndex);
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    final keyIndex = _keyIndexAt(event.localEndPosition);
    if (keyIndex != null) {
      _pressKeyForPointer(event.pointerId, keyIndex);
    } else {
      _releasePointer(event.pointerId);
    }
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _releasePointer(event.pointerId);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _releasePointer(event.pointerId);
  }
}
