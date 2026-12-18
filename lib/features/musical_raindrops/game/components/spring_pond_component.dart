import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// 1D spring-mass shallow water pond occupying the bottom 22% of the screen,
/// complete with 3 floating pastel lily pads that bob and tilt with wave slope.
class SpringPondComponent extends Component {
  static const int columnCount = 50;
  static const double _tension = 180.0;
  static const double _damping = 4.5;
  static const double _spread = 0.22;
  static const double _maxWaveAmplitude = 42.0;
  static const double _maxVelocity = 380.0;

  final List<double> _heights = List<double>.filled(columnCount, 0.0);
  final List<double> _velocities = List<double>.filled(columnCount, 0.0);
  final List<double> _leftDeltas = List<double>.filled(columnCount, 0.0);
  final List<double> _rightDeltas = List<double>.filled(columnCount, 0.0);
  final List<_SurfaceRipple> _surfaceRipples = [];

  Vector2 _viewportSize = Vector2(400, 800);
  double _time = 0;

  final List<_LilyPadSpec> _lilyPads = const [
    _LilyPadSpec(xRatio: 0.20, depth: 0.28, radius: 22, flowerColor: AppColors.softCoral),
    _LilyPadSpec(xRatio: 0.54, depth: 0.58, radius: 28, flowerColor: AppColors.goldenSunbeam),
    _LilyPadSpec(xRatio: 0.80, depth: 0.76, radius: 30, flowerColor: AppColors.softLavender),
  ];

  SpringPondComponent({super.priority = 3});

  /// Read-only view of the 50 spring column wave heights.
  List<double> get waveHeights => List<double>.unmodifiable(_heights);

  /// Y coordinate of the far resting water horizon (top of the bottom 22% pond).
  double get pondTopY => (_viewportSize.y > 0 ? _viewportSize.y : 800.0) * 0.78;

  /// Converts a normalized 2.5D depth `[0.0 = far edge, 1.0 = near bottom]` to screen Y.
  double yForDepth(double depth) {
    final h = _viewportSize.y > 0 ? _viewportSize.y : 800.0;
    final top = pondTopY;
    final span = max(20.0, h - top - 16.0);
    return top + depth.clamp(0.0, 1.0) * span;
  }

  /// Normalized 2.5D depth `[0.0..1.0]` for a screen Y inside the pond.
  double depthForY(double y) {
    final h = _viewportSize.y > 0 ? _viewportSize.y : 800.0;
    final top = pondTopY;
    final span = max(20.0, h - top - 16.0);
    return ((y - top) / span).clamp(0.0, 1.0);
  }

  void updateViewport(Vector2 size) {
    if (size.x > 0 && size.y > 0) {
      _viewportSize = size;
    }
  }

  /// Applies a vertical water impulse at horizontal [x] and optional 2.5D pond [y].
  void splashAt(double x, double impulse, {double? y}) {
    if (impulse.isNaN || impulse.isInfinite) return;
    final width = _viewportSize.x > 0 ? _viewportSize.x : 400.0;
    final clampedX = x.clamp(0.0, width);
    final idx = ((clampedX / width) * (columnCount - 1)).round().clamp(0, columnCount - 1);
    final safeImpulse = impulse.clamp(-220.0, 220.0);

    _velocities[idx] = (_velocities[idx] + safeImpulse).clamp(-_maxVelocity, _maxVelocity);
    if (idx > 0) {
      _velocities[idx - 1] =
          (_velocities[idx - 1] + safeImpulse * 0.45).clamp(-_maxVelocity, _maxVelocity);
    }
    if (idx < columnCount - 1) {
      _velocities[idx + 1] =
          (_velocities[idx + 1] + safeImpulse * 0.45).clamp(-_maxVelocity, _maxVelocity);
    }

    // Spawn expanding concentric elliptical surface ripples at the exact 2.5D impact point
    final impactY = y != null ? max(pondTopY + 4.0, y) : (pondTopY + 12.0);
    final depth = depthForY(impactY);
    if (_surfaceRipples.length < 20) {
      _surfaceRipples.add(
        _SurfaceRipple(
          x: clampedX,
          y: impactY,
          depth: depth,
          maxRadius: (42.0 + safeImpulse.abs() * 0.32) * (0.72 + 0.55 * depth),
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;

    // Clamp dt so frame hitches never destabilize the spring integrator.
    final safeDt = dt.clamp(0.0, 0.033);
    if (safeDt <= 0) return;

    for (var i = 0; i < columnCount; i++) {
      final acc = -_tension * _heights[i] - _damping * _velocities[i];
      _velocities[i] = (_velocities[i] + acc * safeDt).clamp(-_maxVelocity, _maxVelocity);
      _heights[i] = (_heights[i] + _velocities[i] * safeDt)
          .clamp(-_maxWaveAmplitude, _maxWaveAmplitude);
    }

    // Two shallow-water neighbor spread passes
    for (var pass = 0; pass < 2; pass++) {
      for (var i = 0; i < columnCount; i++) {
        if (i > 0) {
          _leftDeltas[i] = _spread * (_heights[i] - _heights[i - 1]);
          _velocities[i - 1] =
              (_velocities[i - 1] + _leftDeltas[i]).clamp(-_maxVelocity, _maxVelocity);
        } else {
          _leftDeltas[i] = 0.0;
        }
        if (i < columnCount - 1) {
          _rightDeltas[i] = _spread * (_heights[i] - _heights[i + 1]);
          _velocities[i + 1] =
              (_velocities[i + 1] + _rightDeltas[i]).clamp(-_maxVelocity, _maxVelocity);
        } else {
          _rightDeltas[i] = 0.0;
        }
      }

      for (var i = 0; i < columnCount; i++) {
        if (i > 0) {
          _heights[i - 1] = (_heights[i - 1] + _leftDeltas[i])
              .clamp(-_maxWaveAmplitude, _maxWaveAmplitude);
        }
        if (i < columnCount - 1) {
          _heights[i + 1] = (_heights[i + 1] + _rightDeltas[i])
              .clamp(-_maxWaveAmplitude, _maxWaveAmplitude);
        }
      }
    }

    // Update expanding surface ripples
    for (final ripple in _surfaceRipples) {
      ripple.elapsed += safeDt;
    }
    _surfaceRipples.removeWhere((r) => r.elapsed >= r.duration);
  }

  double _sampleWaveHeight(double x) {
    final width = _viewportSize.x > 0 ? _viewportSize.x : 400.0;
    final exactIdx = (x.clamp(0.0, width) / width) * (columnCount - 1);
    final i0 = exactIdx.floor().clamp(0, columnCount - 1);
    final i1 = (i0 + 1).clamp(0, columnCount - 1);
    final frac = exactIdx - i0;
    return _heights[i0] * (1.0 - frac) + _heights[i1] * frac;
  }

  double _sampleWaveSlope(double x) {
    final width = _viewportSize.x > 0 ? _viewportSize.x : 400.0;
    final colWidth = width / (columnCount - 1);
    final hLeft = _sampleWaveHeight(x - colWidth);
    final hRight = _sampleWaveHeight(x + colWidth);
    return atan2(hRight - hLeft, colWidth * 2).clamp(-0.35, 0.35);
  }

  @override
  void render(Canvas canvas) {
    if (_viewportSize.x <= 0 || _viewportSize.y <= 0) return;
    final w = _viewportSize.x;
    final h = _viewportSize.y;
    final baseY = pondTopY;
    final colWidth = w / (columnCount - 1);

    // Build smooth water surface path
    final waterPath = Path()..moveTo(0, h);
    waterPath.lineTo(0, baseY + _heights[0]);
    for (var i = 0; i < columnCount - 1; i++) {
      final x0 = i * colWidth;
      final y0 = baseY + _heights[i];
      final x1 = (i + 1) * colWidth;
      final y1 = baseY + _heights[i + 1];
      final midX = (x0 + x1) * 0.5;
      final midY = (y0 + y1) * 0.5;
      waterPath.quadraticBezierTo(x0, y0, midX, midY);
    }
    waterPath.lineTo(w, baseY + _heights[columnCount - 1]);
    waterPath.lineTo(w, h);
    waterPath.close();

    // Translucent layered pond body
    final pondRect = Rect.fromLTRB(0, baseY - _maxWaveAmplitude, w, h);
    final waterPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, baseY),
        Offset(0, h),
        [
          AppColors.softSky.withValues(alpha: 0.62),
          const Color(0xFF3E7CB1).withValues(alpha: 0.78),
          const Color(0xFF234D7B).withValues(alpha: 0.90),
        ],
        [0.0, 0.45, 1.0],
      );
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(waterPath, waterPaint);

    // Soft glowing surface meniscus highlight
    final surfacePath = Path()..moveTo(0, baseY + _heights[0]);
    for (var i = 0; i < columnCount - 1; i++) {
      final x0 = i * colWidth;
      final y0 = baseY + _heights[i];
      final x1 = (i + 1) * colWidth;
      final y1 = baseY + _heights[i + 1];
      surfacePath.quadraticBezierTo(x0, y0, (x0 + x1) * 0.5, (y0 + y1) * 0.5);
    }
    surfacePath.lineTo(w, baseY + _heights[columnCount - 1]);

    canvas.drawPath(
      surfacePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // Expanding concentric elliptical water ripples across the 2.5D pond plane
    for (final ripple in _surfaceRipples) {
      final t = (ripple.elapsed / ripple.duration).clamp(0.0, 1.0);
      final eased = Curves.easeOutCubic.transform(t);
      final rx = 8.0 + (ripple.maxRadius - 8.0) * eased;
      // Perspective foreshortening: flatter near horizon, rounder in foreground
      final perspectiveAspect = 0.18 + 0.18 * ripple.depth;
      final ry = rx * perspectiveAspect;
      final alpha = (1.0 - t) * (0.52 + 0.25 * ripple.depth);
      final waveLift = _sampleWaveHeight(ripple.x) * (1.0 - ripple.depth * 0.55);
      final ryCenter = ripple.y + waveLift;

      canvas.drawOval(
        Rect.fromCenter(center: Offset(ripple.x, ryCenter), width: rx * 2, height: ry * 2),
        Paint()
          ..color = Colors.white.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.6 + 0.8 * ripple.depth) * (1.0 - t * 0.5),
      );
      if (t > 0.14) {
        final rx2 = rx * 0.62;
        final ry2 = rx2 * perspectiveAspect;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(ripple.x, ryCenter), width: rx2 * 2, height: ry2 * 2),
          Paint()
            ..color = Colors.white.withValues(alpha: alpha * 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2 + 0.4 * ripple.depth,
        );
      }
    }

    // Floating pastel lily pads distributed across the 2.5D pond depth
    for (var i = 0; i < _lilyPads.length; i++) {
      final pad = _lilyPads[i];
      final px = pad.xRatio * w;
      final idleBob = sin(_time * 1.4 + i * 2.1) * 2.0;
      final py = yForDepth(pad.depth) +
          _sampleWaveHeight(px) * (1.0 - pad.depth * 0.5) +
          idleBob;
      final slopeAngle = _sampleWaveSlope(px) * (1.0 - pad.depth * 0.4);

      _drawLilyPad(canvas, Offset(px, py), pad.radius, slopeAngle, pad.flowerColor);
    }

    canvas.restore();
    // Keep pondRect referenced cleanly
    assert(pondRect.width > 0);
  }

  void _drawLilyPad(
    Canvas canvas,
    Offset center,
    double r,
    double tiltAngle,
    Color flowerColor,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tiltAngle);

    // Squash vertically for perspective on the water surface
    canvas.scale(1.0, 0.48);

    // Soft shadow under pad
    canvas.drawCircle(
      const Offset(0, 5),
      r,
      Paint()..color = const Color(0xFF142D4C).withValues(alpha: 0.25),
    );

    // Leaf body with classic V-notch
    final padPath = Path()
      ..moveTo(0, 0)
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: r),
        0.25,
        2 * pi - 0.5,
        false,
      )
      ..close();

    canvas.drawPath(
      padPath,
      Paint()..color = AppColors.softMint.withValues(alpha: 0.92),
    );
    canvas.drawPath(
      padPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Tiny pastel lotus blossom resting on the pad
    canvas.scale(1.0, 1.45);
    final petalPaint = Paint()..color = flowerColor.withValues(alpha: 0.95);
    for (var p = 0; p < 5; p++) {
      final a = -pi / 2 + (p - 2) * 0.42;
      final petalOffset = Offset(cos(a) * r * 0.28, sin(a) * r * 0.28 - r * 0.16);
      canvas.drawOval(
        Rect.fromCenter(center: petalOffset, width: r * 0.34, height: r * 0.52),
        petalPaint,
      );
    }
    canvas.drawCircle(
      Offset(0, -r * 0.18),
      r * 0.16,
      Paint()..color = AppColors.goldenSunbeam,
    );

    canvas.restore();
  }
}

class _LilyPadSpec {
  final double xRatio;
  final double depth;
  final double radius;
  final Color flowerColor;

  const _LilyPadSpec({
    required this.xRatio,
    required this.depth,
    required this.radius,
    required this.flowerColor,
  });
}

class _SurfaceRipple {
  final double x;
  final double y;
  final double depth;
  final double maxRadius;
  final double duration = 0.95;
  double elapsed = 0.0;

  _SurfaceRipple({
    required this.x,
    required this.y,
    required this.depth,
    required this.maxRadius,
  });
}
