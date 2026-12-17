import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Deep twilight gradient, subtle shifting aurora, and glowing crescent moon.
class NightSkyBackdropComponent extends Component {
  Vector2 _viewportSize = Vector2.zero();
  double _time = 0;

  NightSkyBackdropComponent({super.priority = 0});

  void updateViewport(Vector2 size) {
    _viewportSize = size;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    if (_viewportSize.x == 0 || _viewportSize.y == 0) return;
    final w = _viewportSize.x;
    final h = _viewportSize.y;

    // Deep soothing twilight sky gradient
    final skyRect = Rect.fromLTWH(0, 0, w, h);
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0C122B), // Deep midnight indigo
          Color(0xFF1A224B), // Dreamy twilight navy
          Color(0xFF2D2A5E), // Soft violet horizon
          Color(0xFF3F356B), // Warm lavender glow above hills
        ],
        stops: [0.0, 0.38, 0.72, 1.0],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // Subtle breathing aurora ribbon
    final auroraShift = sin(_time * 0.25) * w * 0.08;
    final auroraPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(w * 0.55 + auroraShift, h * 0.32),
        w * 0.65,
        [
          AppColors.softLavender.withValues(alpha: 0.10),
          AppColors.softMint.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        [0.0, 0.55, 1.0],
      );
    canvas.drawRect(skyRect, auroraPaint);

    // Glowing Crescent Moon gently bobbing in upper right sky
    final moonBob = sin(_time * 0.6) * 5.0;
    final moonCenter = Offset(w * 0.80, h * 0.17 + moonBob);
    final moonRadius = (w * 0.085).clamp(28.0, 48.0);

    // Outer moon halo
    final haloPaint = Paint()
      ..shader = ui.Gradient.radial(
        moonCenter,
        moonRadius * 2.8,
        [
          AppColors.goldenSunbeam.withValues(alpha: 0.24),
          AppColors.goldenSunbeam.withValues(alpha: 0.08),
          Colors.transparent,
        ],
        [0.0, 0.45, 1.0],
      );
    canvas.drawCircle(moonCenter, moonRadius * 2.8, haloPaint);

    // Crescent path using two overlapping circles
    final moonPath = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moonCenter, radius: moonRadius)),
      Path()
        ..addOval(
          Rect.fromCircle(
            center: moonCenter.translate(moonRadius * 0.42, -moonRadius * 0.18),
            radius: moonRadius * 0.86,
          ),
        ),
    );

    canvas.drawPath(
      moonPath,
      Paint()
        ..color = AppColors.goldenSunbeam.withValues(alpha: 0.95)
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4),
    );
  }
}
