import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Soothing pastel rainy-day twilight sky gradient with gentle distant rain streaks.
class RainySkyBackdropComponent extends Component {
  Vector2 _viewportSize = Vector2.zero();
  double _time = 0;

  final List<_BgStreak> _streaks = List.generate(28, (i) {
    final rng = Random(i * 37 + 11);
    return _BgStreak(
      xRatio: rng.nextDouble(),
      yRatio: rng.nextDouble(),
      length: 18 + rng.nextDouble() * 26,
      speed: 140 + rng.nextDouble() * 90,
      alpha: 0.05 + rng.nextDouble() * 0.07,
    );
  });

  RainySkyBackdropComponent({super.priority = 0});

  void updateViewport(Vector2 size) {
    _viewportSize = size;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_viewportSize.y <= 0) return;
    for (final s in _streaks) {
      s.yRatio += (s.speed * dt) / _viewportSize.y;
      s.xRatio -= (s.speed * 0.12 * dt) / max(1.0, _viewportSize.x);
      if (s.yRatio > 0.85) {
        s.yRatio = -0.05;
      }
      if (s.xRatio < -0.05) {
        s.xRatio = 1.05;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (_viewportSize.x <= 0 || _viewportSize.y <= 0) return;
    final w = _viewportSize.x;
    final h = _viewportSize.y;

    final skyRect = Rect.fromLTWH(0, 0, w, h);
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF16223F), // Calm rainy indigo
          Color(0xFF23355E), // Soft dusk blue
          Color(0xFF334C7A), // Misty slate-sky
          Color(0xFF44618F), // Gentle horizon mist
        ],
        stops: [0.0, 0.35, 0.72, 1.0],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // Subtle breathing misty glow in the upper sky
    final glowShift = sin(_time * 0.22) * w * 0.07;
    final glowPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(w * 0.5 + glowShift, h * 0.28),
        w * 0.7,
        [
          AppColors.softSky.withValues(alpha: 0.12),
          AppColors.softLavender.withValues(alpha: 0.06),
          Colors.transparent,
        ],
        [0.0, 0.55, 1.0],
      );
    canvas.drawRect(skyRect, glowPaint);

    // Soft distant background rain streaks
    final streakPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.2;
    for (final s in _streaks) {
      final x = s.xRatio * w;
      final y = s.yRatio * h;
      streakPaint.color = Colors.white.withValues(alpha: s.alpha);
      canvas.drawLine(
        Offset(x, y),
        Offset(x - s.length * 0.12, y + s.length),
        streakPaint,
      );
    }
  }
}

class _BgStreak {
  double xRatio;
  double yRatio;
  final double length;
  final double speed;
  final double alpha;

  _BgStreak({
    required this.xRatio,
    required this.yRatio,
    required this.length,
    required this.speed,
    required this.alpha,
  });
}
