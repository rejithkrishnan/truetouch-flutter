import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class _TwinkleStar {
  final double nx; // normalized x (0..1)
  final double ny; // normalized y (0..0.78)
  final double radius;
  final double speed;
  final double phase;
  final Color color;

  _TwinkleStar({
    required this.nx,
    required this.ny,
    required this.radius,
    required this.speed,
    required this.phase,
    required this.color,
  });
}

class _ShootingStar {
  double x;
  double y;
  final double vx;
  final double vy;
  double life;
  final double maxLife;

  _ShootingStar({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.maxLife,
  }) : life = maxLife;
}

/// Multi-depth twinkling starfield with occasional dreamy shooting stars.
class StarfieldComponent extends Component {
  final Random _random = Random();
  final List<_TwinkleStar> _stars = [];
  final List<_ShootingStar> _shootingStars = [];
  Vector2 _viewportSize = Vector2.zero();
  double _time = 0;
  double _nextShootingStarIn = 3.5;

  StarfieldComponent({super.priority = 1}) {
    const tints = [
      Colors.white,
      Color(0xFFFFF4D2),
      Color(0xFFD8E6FF),
      Color(0xFFF3E2FF),
    ];
    for (int i = 0; i < 85; i++) {
      _stars.add(
        _TwinkleStar(
          nx: _random.nextDouble(),
          ny: _random.nextDouble() * 0.78,
          radius: _random.nextDouble() * 1.9 + 0.7,
          speed: _random.nextDouble() * 2.2 + 0.8,
          phase: _random.nextDouble() * pi * 2,
          color: tints[_random.nextInt(tints.length)],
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
    if (_viewportSize.x == 0 || _viewportSize.y == 0) return;

    _nextShootingStarIn -= dt;
    if (_nextShootingStarIn <= 0) {
      _nextShootingStarIn = _random.nextDouble() * 5.0 + 4.5;
      final startX = _viewportSize.x * (0.15 + _random.nextDouble() * 0.7);
      final startY = _viewportSize.y * (0.06 + _random.nextDouble() * 0.25);
      final dir = _random.nextBool() ? 1.0 : -1.0;
      _shootingStars.add(
        _ShootingStar(
          x: startX,
          y: startY,
          vx: dir * (220 + _random.nextDouble() * 120),
          vy: 110 + _random.nextDouble() * 70,
          maxLife: 0.95,
        ),
      );
    }

    for (final s in _shootingStars) {
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      s.life -= dt;
    }
    _shootingStars.removeWhere((s) => s.life <= 0);
  }

  @override
  void render(Canvas canvas) {
    if (_viewportSize.x == 0 || _viewportSize.y == 0) return;
    final w = _viewportSize.x;
    final h = _viewportSize.y;

    for (final star in _stars) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * star.speed + star.phase));
      final paint = Paint()..color = star.color.withValues(alpha: twinkle);
      canvas.drawCircle(Offset(star.nx * w, star.ny * h), star.radius, paint);
    }

    for (final s in _shootingStars) {
      final progress = (s.life / s.maxLife).clamp(0.0, 1.0);
      final tailX = s.x - s.vx * 0.16;
      final tailY = s.y - s.vy * 0.16;
      final paint = Paint()
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.9 * progress),
            const Color(0xFFFFCC4D).withValues(alpha: 0.4 * progress),
            Colors.transparent,
          ],
        ).createShader(Rect.fromPoints(Offset(s.x, s.y), Offset(tailX, tailY)));
      canvas.drawLine(Offset(s.x, s.y), Offset(tailX, tailY), paint);
      canvas.drawCircle(
        Offset(s.x, s.y),
        3.0,
        Paint()..color = Colors.white.withValues(alpha: 0.95 * progress),
      );
    }
  }
}
