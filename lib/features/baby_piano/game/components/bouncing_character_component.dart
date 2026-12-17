import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/piano_mode.dart';

/// Physics-driven bouncing music note / star / animal badge on the upper stage.
class BouncingCharacterComponent extends PositionComponent
    with CollisionCallbacks {
  final Color color;
  final String symbol;
  final bool isEmoji;
  final double radius;

  Vector2 velocity;
  double stageWidth;
  double stageTop;
  double stageBottom;

  static const double _gravity = 620.0;
  static const double _lifetime = 2.6;
  static const double _fadeDuration = 0.6;

  double _age = 0.0;
  double _alpha = 1.0;
  double _squashVelocity = 0.0;
  double _squashAmount = 0.0;

  TextPainter? _symbolPainter;

  BouncingCharacterComponent({
    required Vector2 startPosition,
    required this.color,
    required this.symbol,
    required this.isEmoji,
    required this.stageWidth,
    required this.stageTop,
    required this.stageBottom,
    required Random random,
    this.radius = 28.0,
  })  : velocity = Vector2(
          (random.nextDouble() - 0.5) * 240.0,
          -(320.0 + random.nextDouble() * 140.0),
        ),
        super(
          position: startPosition,
          size: Vector2.all(radius * 2),
          anchor: Anchor.center,
          priority: 5,
        );

  /// Factory helper choosing an appropriate symbol for [spec] and [mode].
  factory BouncingCharacterComponent.forKey({
    required PianoKeySpec spec,
    required PianoInstrumentMode mode,
    required Vector2 startPosition,
    required double stageWidth,
    required double stageTop,
    required double stageBottom,
    required Random random,
  }) {
    final isAnimal = mode == PianoInstrumentMode.animals && spec.emoji != null;
    const noteSymbols = ['♪', '♫', '★', '✦'];
    final symbol = isAnimal
        ? spec.emoji!
        : noteSymbols[random.nextInt(noteSymbols.length)];

    return BouncingCharacterComponent(
      startPosition: startPosition,
      color: spec.color,
      symbol: symbol,
      isEmoji: isAnimal,
      stageWidth: stageWidth,
      stageTop: stageTop,
      stageBottom: stageBottom,
      random: random,
    );
  }

  void updateStageBounds({
    required double width,
    required double top,
    required double bottom,
  }) {
    stageWidth = width;
    stageTop = top;
    stageBottom = bottom;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox(radius: radius * 0.85, anchor: Anchor.center, position: size / 2));

    _symbolPainter = TextPainter(
      text: TextSpan(
        text: symbol,
        style: TextStyle(
          fontFamily: 'Quicksand',
          fontSize: isEmoji ? 30 : 28,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          shadows: isEmoji
              ? null
              : const [
                  Shadow(
                    offset: Offset(0, 1.5),
                    blurRadius: 4,
                    color: Color(0x40000000),
                  ),
                ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final safeDt = dt.clamp(0.0, 0.05);

    _age += safeDt;
    if (_age >= _lifetime) {
      removeFromParent();
      return;
    }

    if (_age > _lifetime - _fadeDuration) {
      _alpha = ((_lifetime - _age) / _fadeDuration).clamp(0.0, 1.0);
    }

    // Gravity & integration
    velocity.y += _gravity * safeDt;
    position += velocity * safeDt;

    // Elastic side-wall bounce
    if (position.x - radius < 0) {
      position.x = radius;
      velocity.x = velocity.x.abs() * 0.82;
      _triggerSquash(-0.18);
    } else if (position.x + radius > stageWidth) {
      position.x = max(radius, stageWidth - radius);
      velocity.x = -velocity.x.abs() * 0.82;
      _triggerSquash(-0.18);
    }

    // Gentle ceiling bounce
    if (position.y - radius < stageTop) {
      position.y = stageTop + radius;
      velocity.y = velocity.y.abs() * 0.65;
    }

    // Elastic stage-floor bounce with squash-and-stretch
    if (position.y + radius > stageBottom) {
      position.y = stageBottom - radius;
      if (velocity.y > 45.0) {
        velocity.y = -velocity.y * 0.72;
        _triggerSquash(0.28);
      } else {
        velocity.y = -120.0;
      }
    }

    // Spring squash-and-stretch back to (1, 1)
    const squashStiffness = 280.0;
    const squashDamping = 16.0;
    final force = -squashStiffness * _squashAmount - squashDamping * _squashVelocity;
    _squashVelocity += force * safeDt;
    _squashAmount += _squashVelocity * safeDt;

    scale = Vector2(
      (1.0 + _squashAmount).clamp(0.72, 1.35),
      (1.0 - _squashAmount).clamp(0.72, 1.35),
    );
  }

  void _triggerSquash(double amount) {
    _squashAmount = amount;
    _squashVelocity = 0.0;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is BouncingCharacterComponent) {
      final delta = position - other.position;
      final dist = delta.length;
      if (dist > 0.001) {
        final normal = delta / dist;
        final relVel = velocity - other.velocity;
        final speedAlongNormal = relVel.dot(normal);
        if (speedAlongNormal < 0) {
          final impulse = normal * (-speedAlongNormal * 0.65);
          velocity += impulse;
          other.velocity -= impulse;
          _triggerSquash(0.14);
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (_alpha <= 0.01) return;

    final center = Offset(size.x / 2, size.y / 2);

    // Soft outer glow
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.35 * _alpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, radius * 1.05, glowPaint);

    // Satin pastel badge
    final badgePaint = Paint()
      ..shader = ui.Gradient.radial(
        center.translate(-radius * 0.25, -radius * 0.25),
        radius * 1.2,
        [
          Colors.white.withValues(alpha: 0.92 * _alpha),
          color.withValues(alpha: 0.92 * _alpha),
        ],
        const [0.0, 0.75],
      );
    canvas.drawCircle(center, radius, badgePaint);

    // Subtle rim border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = Colors.white.withValues(alpha: 0.65 * _alpha);
    canvas.drawCircle(center, radius - 1.0, borderPaint);

    // Symbol or emoji
    final tp = _symbolPainter;
    if (tp != null) {
      canvas.saveLayer(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = Color.fromRGBO(255, 255, 255, _alpha),
      );
      tp.paint(
        canvas,
        Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
      );
      canvas.restore();
    }
  }
}
