import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Slow-drifting layered pastel cloud banks along the upper sky.
class ParallaxCloudsComponent extends Component {
  Vector2 _viewportSize = Vector2.zero();
  double _time = 0;

  final List<_CloudSpec> _clouds = const [
    _CloudSpec(baseX: 0.15, baseY: 0.09, scale: 1.05, speed: 6.0, alpha: 0.16, tint: AppColors.softSky),
    _CloudSpec(baseX: 0.52, baseY: 0.06, scale: 1.25, speed: 4.2, alpha: 0.14, tint: Colors.white),
    _CloudSpec(baseX: 0.85, baseY: 0.11, scale: 0.95, speed: 7.5, alpha: 0.15, tint: AppColors.softLavender),
    _CloudSpec(baseX: 0.35, baseY: 0.15, scale: 0.85, speed: 9.0, alpha: 0.12, tint: Colors.white),
    _CloudSpec(baseX: 0.72, baseY: 0.17, scale: 1.10, speed: 5.5, alpha: 0.13, tint: AppColors.softSky),
  ];

  ParallaxCloudsComponent({super.priority = 1});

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
    if (_viewportSize.x <= 0 || _viewportSize.y <= 0) return;
    final w = _viewportSize.x;
    final h = _viewportSize.y;

    for (var i = 0; i < _clouds.length; i++) {
      final c = _clouds[i];
      final wrapW = w + 260;
      final rawX = (c.baseX * w + _time * c.speed) % wrapW;
      final cx = rawX - 130;
      final cy = c.baseY * h + sin(_time * 0.4 + i) * 3.5;

      _drawPuffyCloud(
        canvas,
        Offset(cx, cy),
        44.0 * c.scale,
        c.tint.withValues(alpha: c.alpha),
      );
    }
  }

  void _drawPuffyCloud(Canvas canvas, Offset center, double r, Color color) {
    final paint = Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawCircle(center, r * 0.72, paint);
    canvas.drawCircle(center.translate(-r * 0.58, r * 0.14), r * 0.54, paint);
    canvas.drawCircle(center.translate(r * 0.58, r * 0.14), r * 0.56, paint);
    canvas.drawCircle(center.translate(-r * 0.22, -r * 0.22), r * 0.48, paint);
    canvas.drawCircle(center.translate(r * 0.26, -r * 0.18), r * 0.50, paint);
  }
}

class _CloudSpec {
  final double baseX;
  final double baseY;
  final double scale;
  final double speed;
  final double alpha;
  final Color tint;

  const _CloudSpec({
    required this.baseX,
    required this.baseY,
    required this.scale,
    required this.speed,
    required this.alpha,
    required this.tint,
  });
}
