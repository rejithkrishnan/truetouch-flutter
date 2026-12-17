import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

import '../../models/sky_shape.dart';

/// Physics-driven glowing pastel shape floating in the night sky.
class SkyShapeComponent extends PositionComponent
    with TapCallbacks, CollisionCallbacks {
  final SkyShapeSpec spec;
  final double radius;
  final double screenWidth;
  final double screenHeight;
  final double speedMultiplier;
  final void Function(SkyShapeComponent component) onShapeTap;

  final Random _random = Random();
  late Vector2 velocity;
  double _angularVelocity = 0;
  double _time = 0;
  bool _isTapped = false;

  SkyShapeComponent({
    required this.spec,
    required this.radius,
    required Vector2 position,
    required this.screenWidth,
    required this.screenHeight,
    required this.onShapeTap,
    this.speedMultiplier = 1.0,
    super.priority = 5,
  }) : super(
          position: position,
          size: Vector2.all(radius * 2),
          anchor: Anchor.center,
          scale: Vector2.all(0.1),
        ) {
    final speed = (28 + _random.nextDouble() * 24) * speedMultiplier;
    final angle = -pi / 2 + (_random.nextDouble() - 0.5) * 1.1; // mostly upward/diagonal
    velocity = Vector2(cos(angle) * speed, sin(angle) * speed);
    _angularVelocity = (_random.nextDouble() - 0.5) * 0.6;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox(radius: radius * 0.9, anchor: Anchor.center, position: size / 2));
    // Smooth dreamy fade-in pop
    add(
      ScaleEffect.to(
        Vector2.all(1.0),
        EffectController(duration: 0.45, curve: Curves.easeOutBack),
      ),
    );
  }

  /// Applies an external radial impulse (used by tap shockwave physics).
  void applyImpulse(Vector2 impulse) {
    velocity += impulse;
    _angularVelocity += (_random.nextDouble() - 0.5) * 1.2;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_isTapped) return;

    _time += dt;

    // Gentle breeze + buoyancy + damping for soothing weightless float
    final breezeX = sin(_time * 0.9 + position.y * 0.01) * 16.0 * speedMultiplier;
    final targetVy = -(34.0 + (radius % 15)) * speedMultiplier;
    velocity.x += (breezeX - velocity.x) * 0.4 * dt;
    velocity.y += (targetVy - velocity.y) * 0.5 * dt;

    // Soft damping on high shockwave velocities
    velocity *= pow(0.96, dt * 60).toDouble();
    _angularVelocity *= pow(0.985, dt * 60).toDouble();

    position += velocity * dt;
    angle += _angularVelocity * dt;

    // Soft bounce off left/right edges
    if (position.x - radius < 12) {
      position.x = 12 + radius;
      velocity.x = velocity.x.abs() * 0.8;
    } else if (position.x + radius > screenWidth - 12) {
      position.x = screenWidth - 12 - radius;
      velocity.x = -velocity.x.abs() * 0.8;
    }

    // Recycle gently if it drifts past the top
    if (position.y < -radius * 2) {
      removeFromParent();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (_isTapped || other is! SkyShapeComponent || other._isTapped) return;

    final delta = position - other.position;
    final dist = delta.length;
    if (dist <= 0.001) return;

    final normal = delta / dist;
    final minDist = radius * 0.9 + other.radius * 0.9;
    final overlap = minDist - dist;
    if (overlap > 0) {
      position += normal * (overlap * 0.5);
    }

    // Elastic momentum exchange along collision normal
    final relVel = velocity - other.velocity;
    final velAlongNormal = relVel.dot(normal);
    if (velAlongNormal < 0) {
      const restitution = 0.65;
      final impulse = -(1 + restitution) * velAlongNormal * 0.5;
      velocity += normal * impulse;
      _angularVelocity += (_random.nextDouble() - 0.5) * 0.4;
    }
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    return point.distanceTo(size / 2) <= radius * 1.1;
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_isTapped) return;
    _isTapped = true;
    onShapeTap(this);
    _spawnStarburst();
    removeFromParent();
  }

  void _spawnStarburst() {
    final color = spec.colorToken.color;
    // Dual-layer constellation starburst
    parent?.add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: 26,
          lifespan: 0.75,
          generator: (i) {
            final ang = _random.nextDouble() * 2 * pi;
            final spd = _random.nextDouble() * 170 + 50;
            final isGlow = i.isEven;
            return AcceleratedParticle(
              acceleration: Vector2(0, 35),
              speed: Vector2(cos(ang) * spd, sin(ang) * spd),
              position: position.clone(),
              child: CircleParticle(
                radius: isGlow ? (_random.nextDouble() * 4.5 + 2.5) : 2.2,
                paint: Paint()
                  ..color = isGlow
                      ? color.withValues(alpha: 0.9)
                      : Colors.white.withValues(alpha: 0.95),
              ),
            );
          },
        ),
      )..priority = 6,
    );
  }

  @override
  void render(Canvas canvas) {
    if (_isTapped) return;
    final center = Offset(size.x / 2, size.y / 2);
    final baseColor = spec.colorToken.color;

    // Soft radial starlight aura
    final auraPaint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        radius * 1.45,
        [
          baseColor.withValues(alpha: 0.34),
          baseColor.withValues(alpha: 0.10),
          Colors.transparent,
        ],
        [0.0, 0.55, 1.0],
      );
    canvas.drawCircle(center, radius * 1.45, auraPaint);

    final shapePath = _buildShapePath(center, radius * 0.78);
    final softHighlight = Color.lerp(baseColor, Colors.white, 0.45)!;

    // Translucent moonlit glass fill harmonized with the night sky
    canvas.drawPath(
      shapePath,
      Paint()
        ..shader = ui.Gradient.radial(
          center.translate(-radius * 0.22, -radius * 0.22),
          radius * 1.25,
          [
            softHighlight.withValues(alpha: 0.78),
            baseColor.withValues(alpha: 0.58),
            baseColor.withValues(alpha: 0.32),
          ],
          [0.0, 0.5, 1.0],
        ),
    );

    // Soft glowing rim
    canvas.drawPath(
      shapePath,
      Paint()
        ..color = softHighlight.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  Path _buildShapePath(Offset c, double r) {
    switch (spec.shape) {
      case SkyShapeType.circle:
        return Path()..addOval(Rect.fromCircle(center: c, radius: r));
      case SkyShapeType.square:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: c, width: r * 1.65, height: r * 1.65),
              Radius.circular(r * 0.24),
            ),
          );
      case SkyShapeType.triangle:
        return Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r * 0.92, c.dy + r * 0.78)
          ..lineTo(c.dx - r * 0.92, c.dy + r * 0.78)
          ..close();
      case SkyShapeType.diamond:
        return Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r * 0.78, c.dy)
          ..lineTo(c.dx, c.dy + r)
          ..lineTo(c.dx - r * 0.78, c.dy)
          ..close();
      case SkyShapeType.star:
        final path = Path();
        const points = 5;
        final innerR = r * 0.46;
        for (int i = 0; i < points * 2; i++) {
          final rad = i.isEven ? r : innerR;
          final ang = -pi / 2 + i * pi / points;
          final p = Offset(c.dx + cos(ang) * rad, c.dy + sin(ang) * rad);
          if (i == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        return path..close();
      case SkyShapeType.heart:
        final path = Path();
        path.moveTo(c.dx, c.dy + r * 0.82);
        path.cubicTo(
          c.dx - r * 1.25,
          c.dy + r * 0.15,
          c.dx - r * 0.95,
          c.dy - r * 0.95,
          c.dx,
          c.dy - r * 0.35,
        );
        path.cubicTo(
          c.dx + r * 0.95,
          c.dy - r * 0.95,
          c.dx + r * 1.25,
          c.dy + r * 0.15,
          c.dx,
          c.dy + r * 0.82,
        );
        return path..close();
    }
  }
}
