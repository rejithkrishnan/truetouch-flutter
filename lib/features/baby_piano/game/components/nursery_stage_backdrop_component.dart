import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Soft, calming nursery stage backdrop for the Baby Piano upper playfield.
class NurseryStageBackdropComponent extends PositionComponent {
  double _time = 0.0;

  NurseryStageBackdropComponent() : super(priority: -10);

  void updateViewport(Vector2 viewportSize) {
    size = viewportSize.clone();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    if (size.x <= 0 || size.y <= 0) return;

    final rect = Rect.fromLTWH(0, 0, size.x, size.y);

    // 1. Warm nursery gradient sky -> page background
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.y),
        [
          AppColors.splash,
          AppColors.pageBg,
          const Color(0xFFECD8C3),
        ],
        const [0.0, 0.48, 1.0],
      );
    canvas.drawRect(rect, bgPaint);

    // 2. Soft pastel ambient stage glow behind the upper 45% playfield
    final stageBottom = size.y * 0.45;
    final pulse = 0.5 + 0.5 * sin(_time * 1.1);
    final glowCenter = Offset(size.x * 0.5, stageBottom * 0.55);
    final glowRadius = max(size.x, stageBottom) * 0.55;
    final glowPaint = Paint()
      ..shader = ui.Gradient.radial(
        glowCenter,
        glowRadius,
        [
          AppColors.goldenSunbeam.withValues(alpha: 0.14 + pulse * 0.04),
          AppColors.softPeach.withValues(alpha: 0.08),
          Colors.transparent,
        ],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    // 3. Soft floating nursery bokeh circles
    _drawBokeh(
      canvas,
      Offset(size.x * 0.16, stageBottom * 0.32 + sin(_time * 0.8) * 6),
      size.x * 0.08,
      AppColors.softSky.withValues(alpha: 0.10),
    );
    _drawBokeh(
      canvas,
      Offset(size.x * 0.84, stageBottom * 0.28 + cos(_time * 0.7) * 6),
      size.x * 0.09,
      AppColors.softLavender.withValues(alpha: 0.10),
    );
    _drawBokeh(
      canvas,
      Offset(size.x * 0.52, stageBottom * 0.22 + sin(_time * 0.6 + 1.2) * 5),
      size.x * 0.06,
      AppColors.softMint.withValues(alpha: 0.10),
    );

    // 4. Warm wooden-pastel stage ledge separating upper stage and keyboard
    final ledgeRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, stageBottom - 10, size.x, 22),
      topLeft: const Radius.circular(24),
      topRight: const Radius.circular(24),
    );
    final ledgePaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, stageBottom - 10),
        Offset(0, stageBottom + 12),
        [
          Colors.white.withValues(alpha: 0.45),
          const Color(0xFFE4C9AE).withValues(alpha: 0.65),
        ],
      );
    canvas.drawRRect(ledgeRect, ledgePaint);
  }

  void _drawBokeh(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(center, radius, paint);
  }
}
