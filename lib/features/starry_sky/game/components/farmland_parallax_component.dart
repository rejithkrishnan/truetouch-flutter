import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class _Firefly {
  double nx;
  double ny;
  final double speedY;
  final double driftFreq;
  final double phase;
  final double radius;

  _Firefly({
    required this.nx,
    required this.ny,
    required this.speedY,
    required this.driftFreq,
    required this.phase,
    required this.radius,
  });
}

/// Endless 3-layer parallax fantasy farmland horizon with spinning windmill,
/// warm glowing barn windows, and rising Golden Sunbeam fireflies.
class FarmlandParallaxComponent extends Component {
  final Random _random = Random();
  final List<_Firefly> _fireflies = [];
  Vector2 _viewportSize = Vector2.zero();
  double _scrollFar = 0;
  double _scrollMid = 0;
  double _scrollNear = 0;
  double _time = 0;

  FarmlandParallaxComponent({super.priority = 2}) {
    for (int i = 0; i < 22; i++) {
      _fireflies.add(
        _Firefly(
          nx: _random.nextDouble(),
          ny: 0.55 + _random.nextDouble() * 0.42,
          speedY: 0.015 + _random.nextDouble() * 0.025,
          driftFreq: 1.2 + _random.nextDouble() * 1.5,
          phase: _random.nextDouble() * pi * 2,
          radius: 1.8 + _random.nextDouble() * 2.0,
        ),
      );
    }
  }

  void updateViewport(Vector2 size) {
    _viewportSize = size;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_viewportSize.x == 0) return;

    // Gentle endless parallax drift
    _scrollFar = (_scrollFar + 8.0 * dt) % _viewportSize.x;
    _scrollMid = (_scrollMid + 16.0 * dt) % _viewportSize.x;
    _scrollNear = (_scrollNear + 28.0 * dt) % _viewportSize.x;

    for (final f in _fireflies) {
      f.ny -= f.speedY * dt;
      f.nx += sin(_time * f.driftFreq + f.phase) * 0.008 * dt;
      if (f.ny < 0.48) {
        f.ny = 0.96;
        f.nx = _random.nextDouble();
      }
    }
  }

  void _drawRepeatingHill(
    Canvas canvas,
    double w,
    double h,
    double baseY,
    double amp,
    double offset,
    Color color, {
    void Function(Canvas, double tileX, double hillTopY)? drawDetails,
  }) {
    final paint = Paint()..color = color;
    for (int tile = -1; tile <= 1; tile++) {
      final startX = tile * w - offset;
      final path = Path()
        ..moveTo(startX, h)
        ..lineTo(startX, baseY)
        ..cubicTo(
          startX + w * 0.25,
          baseY - amp,
          startX + w * 0.50,
          baseY + amp * 0.7,
          startX + w * 0.75,
          baseY - amp * 0.65,
        )
        ..cubicTo(
          startX + w * 0.88,
          baseY - amp * 0.95,
          startX + w * 0.95,
          baseY - amp * 0.15,
          startX + w,
          baseY,
        )
        ..lineTo(startX + w, h)
        ..close();

      canvas.drawPath(path, paint);
      drawDetails?.call(canvas, startX, baseY);
    }
  }

  void _drawFarmhouseAndWindmill(Canvas canvas, double tileX, double baseY, double w) {
    final silhouettePaint = Paint()..color = const Color(0xFF1F1D44);
    final windowPaint = Paint()
      ..color = AppColors.goldenSunbeam.withValues(alpha: 0.88)
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);

    // Cozy barn silhouette
    final barnX = tileX + w * 0.30;
    final barnY = baseY - 12;
    final barnBody = Path()
      ..moveTo(barnX, barnY)
      ..lineTo(barnX, barnY - 26)
      ..lineTo(barnX + 18, barnY - 40)
      ..lineTo(barnX + 36, barnY - 26)
      ..lineTo(barnX + 36, barnY)
      ..close();
    canvas.drawPath(barnBody, silhouettePaint);

    // Warm glowing barn windows
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barnX + 8, barnY - 20, 7, 8),
        const Radius.circular(1.5),
      ),
      windowPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barnX + 21, barnY - 20, 7, 8),
        const Radius.circular(1.5),
      ),
      windowPaint,
    );

    // Spinning fantasy windmill
    final millX = tileX + w * 0.72;
    final millY = baseY - 16;
    final tower = Path()
      ..moveTo(millX - 7, millY)
      ..lineTo(millX - 4, millY - 36)
      ..lineTo(millX + 4, millY - 36)
      ..lineTo(millX + 7, millY)
      ..close();
    canvas.drawPath(tower, silhouettePaint);
    canvas.drawCircle(Offset(millX, millY - 24), 2.8, windowPaint);

    final hub = Offset(millX, millY - 34);
    final bladePaint = Paint()
      ..color = const Color(0xFF332F66)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 4; i++) {
      final angle = _time * 0.6 + i * (pi / 2);
      canvas.drawLine(
        hub,
        Offset(hub.dx + cos(angle) * 20, hub.dy + sin(angle) * 20),
        bladePaint,
      );
    }
  }

  @override
  void render(Canvas canvas) {
    if (_viewportSize.x == 0 || _viewportSize.y == 0) return;
    final w = _viewportSize.x;
    final h = _viewportSize.y;

    // Far misty hill
    _drawRepeatingHill(
      canvas,
      w,
      h,
      h * 0.80,
      28,
      _scrollFar,
      const Color(0xFF282556),
    );

    // Mid meadow with barn & windmill silhouettes
    _drawRepeatingHill(
      canvas,
      w,
      h,
      h * 0.86,
      24,
      _scrollMid,
      const Color(0xFF1F1D44),
      drawDetails: (c, tx, by) => _drawFarmhouseAndWindmill(c, tx, by, w),
    );

    // Near foreground meadow
    _drawRepeatingHill(
      canvas,
      w,
      h,
      h * 0.92,
      18,
      _scrollNear,
      const Color(0xFF131936),
    );

    // Ambient Golden Sunbeam fireflies
    for (final f in _fireflies) {
      final pulse = 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * 3.0 + f.phase));
      final cx = (f.nx % 1.0) * w;
      final cy = f.ny * h;
      canvas.drawCircle(
        Offset(cx, cy),
        f.radius * 2.5,
        Paint()..color = AppColors.goldenSunbeam.withValues(alpha: 0.16 * pulse),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        f.radius,
        Paint()..color = AppColors.goldenSunbeam.withValues(alpha: 0.9 * pulse),
      );
    }
  }
}
