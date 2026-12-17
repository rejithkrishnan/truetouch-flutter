import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/piano_mode.dart';

/// A single tactile PBR-inspired Nursery Palette key with spring-damper physics.
class PianoKeyComponent extends PositionComponent {
  PianoKeySpec spec;
  PianoInstrumentMode mode;
  bool showNoteLabels;

  /// Spring-damper parameters (overdamped-ish crisp toddler tactile feel).
  final double stiffness;
  final double damping;

  /// Current normalized press depth in `[0.0, 1.0]`.
  double pressDepth = 0.0;
  double _velocity = 0.0;
  bool _isPressed = false;

  /// Emissive bloom intensity (`0.0..1.0`) triggered on press and decaying over time.
  double _emissiveGlow = 0.0;
  double _pinVibrationTime = 0.0;

  TextPainter? _labelPainter;
  String? _cachedLabelText;
  PianoInstrumentMode? _cachedMode;
  bool? _cachedShowLabels;

  PianoKeyComponent({
    required this.spec,
    required this.mode,
    required this.showNoteLabels,
    this.stiffness = 460.0,
    this.damping = 34.0,
  });

  bool get isPressed => _isPressed;

  /// Triggers an immediate key press and emissive bloom.
  void triggerPress() {
    _isPressed = true;
    _emissiveGlow = 1.0;
    _pinVibrationTime = 0.35;
    // Give a crisp downward velocity impulse so even quick taps visibly depress.
    if (_velocity < 6.0) {
      _velocity = 8.0;
    }
  }

  /// Releases the held key so the spring returns smoothly to rest (`0.0`).
  void releasePress() {
    _isPressed = false;
  }

  /// Updates [spec], [mode], and [showNoteLabels] in place.
  void updateSpec({
    required PianoKeySpec newSpec,
    required PianoInstrumentMode newMode,
    required bool newShowNoteLabels,
  }) {
    spec = newSpec;
    mode = newMode;
    showNoteLabels = newShowNoteLabels;
    _labelPainter = null;
  }

  /// Advances the spring-damper press simulation by [dt] seconds.
  ///
  /// Exposed publicly so unit tests can verify convergence cleanly.
  void stepSpring(double dt) {
    final safeDt = dt.clamp(0.0, 0.05);
    if (safeDt <= 0.0) return;

    final target = _isPressed ? 1.0 : 0.0;
    final force = stiffness * (target - pressDepth) - damping * _velocity;
    _velocity += force * safeDt;
    pressDepth += _velocity * safeDt;

    if (pressDepth <= 0.0) {
      pressDepth = 0.0;
      if (!_isPressed && _velocity < 0.0) {
        _velocity = 0.0;
      }
    } else if (pressDepth >= 1.0) {
      pressDepth = 1.0;
      if (_isPressed && _velocity > 0.0) {
        _velocity = 0.0;
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    stepSpring(dt);
    if (_emissiveGlow > 0.0) {
      _emissiveGlow = max(0.0, _emissiveGlow - dt * 2.4);
    }
    if (_pinVibrationTime > 0.0) {
      _pinVibrationTime = max(0.0, _pinVibrationTime - dt);
    }
  }

  @override
  void render(Canvas canvas) {
    if (size.x <= 0 || size.y <= 0) return;

    const cornerRadius = Radius.circular(24);
    final travelY = pressDepth * 8.0;

    // 1. Dynamic Ambient Occlusion (AO) shadow below the bottom lip that compresses on press.
    final aoOffset = 10.0 - pressDepth * 7.5;
    final aoBlur = 12.0 - pressDepth * 7.0;
    final aoAlpha = 0.24 - pressDepth * 0.06;
    final aoRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, travelY + aoOffset, size.x - 4, size.y - 2),
      cornerRadius,
    );
    final aoPaint = Paint()
      ..color = Colors.black.withValues(alpha: aoAlpha)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, aoBlur);
    canvas.drawRRect(aoRect, aoPaint);

    // Main key body rect shifted down by spring travel.
    final keyRect = Rect.fromLTWH(0, travelY, size.x, size.y - 6);
    final keyRRect = RRect.fromRectAndRadius(keyRect, cornerRadius);

    // 2. Soft additive emissive bloom (BlendMode.plus) radiating upward on press.
    if (_emissiveGlow > 0.01) {
      final bloomRect = Rect.fromLTWH(
        -6,
        travelY - 18,
        size.x + 12,
        size.y * 0.72,
      );
      final bloomPaint = Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(size.x * 0.5, travelY + size.y * 0.25),
          max(size.x, size.y) * 0.65,
          [
            spec.color.withValues(alpha: 0.45 * _emissiveGlow),
            Colors.white.withValues(alpha: 0.22 * _emissiveGlow),
            Colors.transparent,
          ],
          const [0.0, 0.45, 1.0],
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bloomRect, cornerRadius),
        bloomPaint,
      );
    }

    // 3. Satin vertical sheen gradient across the key face.
    final hsl = HSLColor.fromColor(spec.color);
    final topColor = hsl
        .withLightness((hsl.lightness + 0.09).clamp(0.0, 0.94))
        .toColor();
    final bottomColor = hsl
        .withLightness((hsl.lightness - 0.10).clamp(0.08, 1.0))
        .toColor();

    final bodyPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, keyRect.top),
        Offset(0, keyRect.bottom),
        [topColor, spec.color, bottomColor],
        const [0.0, 0.45, 1.0],
      );
    canvas.drawRRect(keyRRect, bodyPaint);

    // 4. Subtle wood-grain & vibrating brass mounting pins in Xylophone mode.
    if (mode == PianoInstrumentMode.xylophone) {
      _renderXylophoneDetails(canvas, keyRect, keyRRect);
    }

    // 5. Top beveled rim highlight.
    canvas.save();
    canvas.clipRRect(keyRRect);
    final bevelPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, keyRect.top),
        Offset(0, keyRect.top + 18),
        [
          Colors.white.withValues(alpha: 0.52 - pressDepth * 0.14),
          Colors.white.withValues(alpha: 0.0),
        ],
      );
    canvas.drawRect(
      Rect.fromLTWH(keyRect.left, keyRect.top, keyRect.width, 18),
      bevelPaint,
    );

    // Subtle crisp glass border around the key.
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = Colors.white.withValues(alpha: 0.42);
    canvas.drawRRect(keyRRect.deflate(0.8), borderPaint);
    canvas.restore();

    // 6. Key label or animal emoji.
    _renderKeyLabel(canvas, keyRect);
  }

  void _renderXylophoneDetails(
    Canvas canvas,
    Rect keyRect,
    RRect keyRRect,
  ) {
    canvas.save();
    canvas.clipRRect(keyRRect);
    final grainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.12);
    for (int i = 1; i <= 5; i++) {
      final y = keyRect.top + (keyRect.height / 6) * i;
      final path = Path()
        ..moveTo(keyRect.left, y)
        ..quadraticBezierTo(
          keyRect.center.dx,
          y + (i.isEven ? 4 : -4),
          keyRect.right,
          y,
        );
      canvas.drawPath(path, grainPaint);
    }
    canvas.restore();

    // Vibrating brass mounting pins near top and bottom of each xylophone bar.
    final jitterX = _pinVibrationTime > 0
        ? sin(_pinVibrationTime * 75.0) * 1.4
        : 0.0;
    final topPinCenter = Offset(keyRect.center.dx + jitterX, keyRect.top + 20);
    final bottomPinCenter =
        Offset(keyRect.center.dx - jitterX, keyRect.bottom - 20);
    _drawBrassPin(canvas, topPinCenter);
    _drawBrassPin(canvas, bottomPinCenter);
  }

  void _drawBrassPin(Canvas canvas, Offset center) {
    const radius = 5.5;
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25);
    canvas.drawCircle(center.translate(0, 1.5), radius, shadowPaint);

    final brassPaint = Paint()
      ..shader = ui.Gradient.radial(
        center.translate(-1.5, -1.5),
        radius * 1.3,
        const [
          Color(0xFFFFF3B0),
          Color(0xFFE0A938),
          Color(0xFF9C6D14),
        ],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawCircle(center, radius, brassPaint);
  }

  void _renderKeyLabel(Canvas canvas, Rect keyRect) {
    final String? displayText = mode == PianoInstrumentMode.animals
        ? spec.emoji
        : (showNoteLabels ? spec.noteLabel : null);

    if (displayText == null || displayText.isEmpty) return;

    if (_labelPainter == null ||
        _cachedLabelText != displayText ||
        _cachedMode != mode ||
        _cachedShowLabels != showNoteLabels) {
      _cachedLabelText = displayText;
      _cachedMode = mode;
      _cachedShowLabels = showNoteLabels;

      final isAnimal = mode == PianoInstrumentMode.animals;
      _labelPainter = TextPainter(
        text: TextSpan(
          text: displayText,
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontSize: isAnimal ? min(size.x * 0.52, 40) : min(size.x * 0.34, 22),
            fontWeight: FontWeight.w800,
            color: Colors.white,
            shadows: isAnimal
                ? null
                : const [
                    Shadow(
                      offset: Offset(0, 1.5),
                      blurRadius: 3,
                      color: Color(0x4D000000),
                    ),
                  ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }

    final tp = _labelPainter!;
    final dx = keyRect.center.dx - tp.width / 2;
    final dy = mode == PianoInstrumentMode.animals
        ? keyRect.bottom - tp.height - 28
        : keyRect.bottom - tp.height - 22;
    tp.paint(canvas, Offset(dx, dy));
  }
}
