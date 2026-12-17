import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Expanding starlight shockwave ring triggered on shape or sky taps.
class ShockwaveRingComponent extends PositionComponent {
  final Color color;
  final double maxRadius;
  final double duration;
  double _elapsed = 0;

  ShockwaveRingComponent({
    required super.position,
    required this.color,
    this.maxRadius = 110,
    this.duration = 0.55,
    super.priority = 4,
  }) : super(anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / duration).clamp(0.0, 1.0);
    final eased = Curves.easeOut.transform(t);
    final radius = 14.0 + (maxRadius - 14.0) * eased;
    final alpha = (1.0 - t) * 0.65;

    final paint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5 * (1.0 - t * 0.6);
    canvas.drawCircle(Offset.zero, radius, paint);
  }
}
