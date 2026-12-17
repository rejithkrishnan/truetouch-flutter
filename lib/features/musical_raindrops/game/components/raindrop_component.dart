import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

import '../../models/raindrop_note.dart';

/// Physically-simulated translucent liquid raindrop with:
/// - Cloud condensation & surface-tension detachment
/// - True gravity + quadratic aerodynamic drag (mass-dependent terminal velocity)
/// - Capillary surface-tension wobble (Rayleigh oscillation) deforming Bezier curves
/// - Translucent Fresnel glass/water optics, internal bottom caustic lens glow,
///   crisp specular highlights, and a delicate falling vapor trail
/// - Realistic liquid crown splash & Worthington pond-impact jet
class RaindropComponent extends PositionComponent
    with CollisionCallbacks, TapCallbacks {
  final RaindropNote note;
  final double radius;
  double screenWidth;
  double pondTopY;
  double speedMultiplier;
  final double Function() getWindX;
  final void Function(RaindropComponent drop) onDropTap;
  final void Function(RaindropComponent drop, double x, double impulse) onPondHit;

  final Random _random = Random();
  late Vector2 velocity;

  // Mass proxy (normalized around radius = 38px)
  late final double _mass;

  // Cloud condensation phase (swells on cloud edge before detaching)
  bool _isCondensing;
  double _condenseProgress;
  final double _condenseDuration = 0.34;

  // Capillary surface-tension oscillator (Rayleigh n=2 mode)
  double _wobble = 0.0;
  double _wobbleVel = 0.0;
  late final double _wobbleFreq;

  // Delicate falling vapor trail positions (in world coordinates)
  final List<Vector2> _trail = [];
  double _trailSampleTimer = 0.0;

  double _time = 0.0;
  final double _phaseOffset;
  bool _isTapped = false;
  bool _reachedPond = false;

  RaindropComponent({
    required this.note,
    required this.radius,
    required Vector2 position,
    required this.screenWidth,
    required this.pondTopY,
    required this.getWindX,
    required this.onDropTap,
    required this.onPondHit,
    this.speedMultiplier = 1.0,
    bool startCondensing = true,
    super.priority = 5,
  })  : _phaseOffset = Random().nextDouble() * pi * 2,
        _isCondensing = startCondensing,
        _condenseProgress = startCondensing ? 0.0 : 1.0,
        super(
          position: position,
          size: Vector2(radius * 2.2, radius * 2.7),
          anchor: Anchor.center,
        ) {
    _mass = pow(radius / 38.0, 2).toDouble().clamp(0.7, 1.5);
    // Smaller drops oscillate faster due to higher surface-tension-to-mass ratio
    _wobbleFreq = 11.5 / sqrt(_mass);

    if (startCondensing) {
      velocity = Vector2.zero();
      scale.setAll(0.18);
    } else {
      // Initial staggered drops start already falling near gentle terminal velocity
      final initVy = (78.0 + _random.nextDouble() * 24.0) * speedMultiplier;
      velocity = Vector2((_random.nextDouble() - 0.5) * 14.0, initVy);
      scale.setAll(1.0);
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(
      CircleHitbox(
        radius: radius * 1.25, // Generous toddler tap target for smaller drops
        anchor: Anchor.center,
        position: Vector2(size.x * 0.5, size.y * 0.56),
      ),
    );
  }

  void updateBounds({
    required double screenWidth,
    required double pondTopY,
    required double speedMultiplier,
  }) {
    this.screenWidth = screenWidth;
    this.pondTopY = pondTopY;
    this.speedMultiplier = speedMultiplier;
  }

  /// Applies an external wind/breeze impulse and excites liquid surface wobble.
  void applyImpulse(Vector2 impulse) {
    if (_isTapped || _reachedPond) return;
    if (_isCondensing) {
      // Breeze shakes the condensing drop loose immediately
      _isCondensing = false;
      _condenseProgress = 1.0;
      scale.setAll(1.0);
    }
    velocity += impulse / _mass;
    _exciteWobble((impulse.length / 180.0).clamp(0.08, 0.35));
  }

  void _exciteWobble(double amount) {
    _wobbleVel = (_wobbleVel + amount * _wobbleFreq).clamp(-6.0, 6.0);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_isTapped || _reachedPond) return;

    final safeDt = dt.clamp(0.0, 0.04);
    _time += safeDt;

    // 1. Condensation phase: swell gently on the cloud bottom before detaching
    if (_isCondensing) {
      _condenseProgress += safeDt / _condenseDuration;
      final t = _condenseProgress.clamp(0.0, 1.0);
      final eased = Curves.easeOutCubic.transform(t);
      // Slightly elongated vertically as gravity pulls the hanging droplet
      scale.setValues(0.18 + 0.78 * eased, 0.22 + 0.86 * eased);
      position.y += 10.0 * safeDt * eased;

      if (_condenseProgress >= 1.0) {
        _isCondensing = false;
        scale.setAll(1.0);
        // Surface tension snap imparts an initial vertical stretch wobble
        velocity.y = 26.0 * speedMultiplier;
        _exciteWobble(0.28);
      }
      return;
    }

    // 2. True Gravity + Quadratic Aerodynamic Drag
    // Tuned for realistic acceleration while capping terminal velocity in a
    // soothing, toddler-tappable range (~95-140 px/s * speedMultiplier).
    final gravity = 210.0 * speedMultiplier * speedMultiplier;
    final terminalVy = (102.0 + (_mass - 1.0) * 32.0) * speedMultiplier;
    // At terminalVy: gravity == dragCoeff * terminalVy^2 / mass
    final dragCoeffY = (gravity * _mass) / max(1.0, terminalVy * terminalVy);

    final ay = gravity - (dragCoeffY * velocity.y * velocity.y.abs()) / _mass;

    // Coherent ambient wind + delicate local turbulence
    final windX = (getWindX() + sin(_time * 1.9 + _phaseOffset) * 14.0) *
        speedMultiplier;
    final relVx = windX - velocity.x;
    final ax = (relVx * 2.2) / _mass;

    velocity.x += ax * safeDt;
    velocity.y += ay * safeDt;

    // Clamp extreme spikes so toddler taps always feel calm
    velocity.x = velocity.x.clamp(-180.0, 180.0);
    velocity.y = velocity.y.clamp(-140.0, terminalVy * 1.85);

    position += velocity * safeDt;

    // 3. Capillary surface-tension harmonic oscillator (liquid wobble)
    // Natural continuous micro-shimmer + damped oscillations from impacts
    final microDrive = sin(_time * _wobbleFreq * 0.55 + _phaseOffset) * 0.012;
    final wobbleAcc =
        -(_wobbleFreq * _wobbleFreq) * (_wobble - microDrive) -
        3.6 * _wobbleVel;
    _wobbleVel += wobbleAcc * safeDt;
    _wobble = (_wobble + _wobbleVel * safeDt).clamp(-0.24, 0.24);

    // 4. Velocity-aligned aerodynamic tilt (points tail along incoming airflow)
    final targetAngle = atan2(-velocity.x, max(45.0, velocity.y)).clamp(-0.42, 0.42);
    angle += (targetAngle - angle) * (8.0 * safeDt).clamp(0.0, 1.0);

    // 5. Sample faint falling vapor trail
    _trailSampleTimer += safeDt;
    if (_trailSampleTimer >= 0.045) {
      _trailSampleTimer = 0.0;
      _trail.insert(0, position.clone());
      if (_trail.length > 5) {
        _trail.removeLast();
      }
    }

    // 6. Soft bounce off left/right screen margins with liquid wobble
    if (position.x - radius < 10) {
      position.x = 10 + radius;
      velocity.x = velocity.x.abs() * 0.45;
      _exciteWobble(0.18);
    } else if (position.x + radius > screenWidth - 10) {
      position.x = screenWidth - 10 - radius;
      velocity.x = -velocity.x.abs() * 0.45;
      _exciteWobble(0.18);
    }

    // 7. Reached the spring pond surface
    if (position.y + radius * 0.65 >= pondTopY) {
      _reachedPond = true;
      final impulse = (velocity.y * 1.15 * _mass).clamp(55.0, 185.0);
      _spawnPondImpactSplash();
      onPondHit(this, position.x, impulse);
      removeFromParent();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (_isTapped || _reachedPond || _isCondensing) return;
    if (other is! RaindropComponent ||
        other._isTapped ||
        other._reachedPond ||
        other._isCondensing) {
      return;
    }

    final delta = position - other.position;
    final dist = delta.length;
    if (dist <= 0.001) return;

    final normal = delta / dist;
    final minDist = radius * 0.92 + other.radius * 0.92;
    final overlap = minDist - dist;
    if (overlap > 0) {
      final totalMass = _mass + other._mass;
      position += normal * (overlap * (other._mass / totalMass));
    }

    // Soft-body liquid collision: low restitution + visible surface wobble + mist beads
    final relVel = velocity - other.velocity;
    final velAlongNormal = relVel.dot(normal);
    if (velAlongNormal < 0) {
      const restitution = 0.36; // Water droplets deform rather than bounce like billiard balls
      final invMassSum = (1.0 / _mass) + (1.0 / other._mass);
      final j = -(1.0 + restitution) * velAlongNormal / invMassSum;
      velocity += normal * (j / _mass);
      other.velocity -= normal * (j / other._mass);

      final wobbleKick = (-velAlongNormal / 140.0).clamp(0.08, 0.28);
      _exciteWobble(wobbleKick);
      other._exciteWobble(wobbleKick);

      if (-velAlongNormal > 35.0) {
        _spawnCollisionMist((position + other.position) * 0.5);
      }
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_isTapped || _reachedPond) return;
    _isTapped = true;
    event.handled = true;

    _spawnTapLiquidBurst();
    _spawnShockwave();
    _spawnRisingNoteGlyph();
    onDropTap(this);
    removeFromParent();
  }

  void _spawnCollisionMist(Vector2 midPoint) {
    final parentComp = parent;
    if (parentComp == null) return;
    parentComp.add(
      ParticleSystemComponent(
        position: midPoint,
        priority: 6,
        particle: Particle.generate(
          count: 4,
          lifespan: 0.32,
          generator: (i) {
            final theta = _random.nextDouble() * pi * 2;
            final speed = 28 + _random.nextDouble() * 38;
            return AcceleratedParticle(
              acceleration: Vector2(0, 180),
              speed: Vector2(cos(theta) * speed, sin(theta) * speed),
              child: CircleParticle(
                radius: 1.5 + _random.nextDouble() * 1.4,
                paint: Paint()..color = Colors.white.withValues(alpha: 0.65),
              ),
            );
          },
        ),
      ),
    );
  }

  void _spawnTapLiquidBurst() {
    final parentComp = parent;
    if (parentComp == null) return;

    // Realistic translucent water droplets spraying outward under gravity
    parentComp.add(
      ParticleSystemComponent(
        position: position.clone(),
        priority: 7,
        particle: Particle.generate(
          count: 18,
          lifespan: 0.62,
          generator: (i) {
            final theta = (i / 18) * pi * 2 + (_random.nextDouble() - 0.5) * 0.28;
            final speed = 65 + _random.nextDouble() * 135;
            final r = 2.0 + _random.nextDouble() * 3.8;
            final tint = i % 3 == 0 ? Colors.white : note.color;
            return AcceleratedParticle(
              acceleration: Vector2(0, 340),
              speed: Vector2(cos(theta) * speed, sin(theta) * speed - 45),
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final alpha = (1.0 - particle.progress).clamp(0.0, 1.0);
                  final currR = r * (1.0 - particle.progress * 0.45);
                  // Translucent bead with tiny white specular dot
                  canvas.drawCircle(
                    Offset.zero,
                    currR,
                    Paint()..color = tint.withValues(alpha: alpha * 0.62),
                  );
                  canvas.drawCircle(
                    Offset.zero,
                    currR,
                    Paint()
                      ..color = Colors.white.withValues(alpha: alpha * 0.78)
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 0.9,
                  );
                  canvas.drawCircle(
                    Offset(-currR * 0.3, -currR * 0.3),
                    currR * 0.28,
                    Paint()..color = Colors.white.withValues(alpha: alpha * 0.95),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void _spawnPondImpactSplash() {
    final parentComp = parent;
    if (parentComp == null) return;

    // 1. Crown splash: symmetrical arc of water beads rising from the surface
    parentComp.add(
      ParticleSystemComponent(
        position: Vector2(position.x, pondTopY),
        priority: 7,
        particle: Particle.generate(
          count: 10,
          lifespan: 0.48,
          generator: (i) {
            final t = i / 9.0; // 0..1 across crown arc
            final theta = -pi * 0.84 + t * (pi * 0.68);
            final speed = 65 + _random.nextDouble() * 55;
            final r = 1.8 + _random.nextDouble() * 2.2;
            return AcceleratedParticle(
              acceleration: Vector2(0, 320),
              speed: Vector2(cos(theta) * speed, sin(theta) * speed),
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final alpha = (1.0 - particle.progress).clamp(0.0, 1.0);
                  canvas.drawCircle(
                    Offset.zero,
                    r * (1.0 - particle.progress * 0.35),
                    Paint()..color = Colors.white.withValues(alpha: alpha * 0.82),
                  );
                },
              ),
            );
          },
        ),
      ),
    );

    // 2. Worthington central jet: vertical water column popping straight up
    parentComp.add(
      ParticleSystemComponent(
        position: Vector2(position.x, pondTopY + 2),
        priority: 7,
        particle: Particle.generate(
          count: 3,
          lifespan: 0.56,
          generator: (i) {
            return AcceleratedParticle(
              acceleration: Vector2(0, 340),
              speed: Vector2((_random.nextDouble() - 0.5) * 14, -(115.0 + i * 28.0)),
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final alpha = (1.0 - particle.progress).clamp(0.0, 1.0);
                  final beadR = (3.4 - i * 0.6) * (1.0 - particle.progress * 0.3);
                  canvas.drawCircle(
                    Offset.zero,
                    beadR,
                    Paint()..color = note.color.withValues(alpha: alpha * 0.45),
                  );
                  canvas.drawCircle(
                    Offset.zero,
                    beadR,
                    Paint()
                      ..color = Colors.white.withValues(alpha: alpha * 0.85)
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 1.0,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void _spawnShockwave() {
    final parentComp = parent;
    if (parentComp == null) return;
    parentComp.add(
      _TapShockwaveRing(
        position: position.clone(),
        color: note.color,
        maxRadius: radius * 2.5,
      ),
    );
  }

  void _spawnRisingNoteGlyph() {
    final parentComp = parent;
    if (parentComp == null) return;
    parentComp.add(
      _RisingNoteGlyph(
        position: position.clone(),
        color: note.color,
        glyph: _random.nextBool() ? '♪' : '♫',
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    // Render delicate falling vapor wake behind the droplet (in local coords)
    if (!_isCondensing && _trail.length >= 2) {
      canvas.save();
      canvas.translate(size.x * 0.5, size.y * 0.5);
      canvas.rotate(-angle);
      for (var i = 0; i < _trail.length; i++) {
        final offset = _trail[i] - position;
        final frac = 1.0 - (i / _trail.length);
        final beadR = (2.2 + radius * 0.04) * frac;
        canvas.drawCircle(
          Offset(offset.x, offset.y - radius * 0.55),
          beadR,
          Paint()..color = Colors.white.withValues(alpha: 0.14 * frac),
        );
      }
      canvas.restore();
    }

    final cx = size.x * 0.5;
    final cy = size.y * 0.56;

    // Aerodynamic flattening at higher speeds + capillary Rayleigh wobble
    final speedFlatten = ((velocity.y - 70.0) / 260.0).clamp(-0.06, 0.12);
    final rx = radius * (1.0 + _wobble * 0.52 + speedFlatten * 0.35);
    final ry = radius * (1.0 - _wobble * 0.42 - speedFlatten * 0.25);

    // Organic liquid teardrop: tapered tail at top, fuller heavy bottom belly
    final tipY = cy - ry * 1.32;
    final bottomY = cy + ry * 0.90;
    final dropPath = Path()
      ..moveTo(cx, tipY)
      ..cubicTo(
        cx + rx * 0.28,
        cy - ry * 0.70,
        cx + rx * 1.06,
        cy - ry * 0.04,
        cx + rx * 0.98,
        cy + ry * 0.40,
      )
      ..cubicTo(
        cx + rx * 0.92,
        cy + ry * 0.78,
        cx + rx * 0.50,
        bottomY,
        cx,
        bottomY,
      )
      ..cubicTo(
        cx - rx * 0.50,
        bottomY,
        cx - rx * 0.92,
        cy + ry * 0.78,
        cx - rx * 0.98,
        cy + ry * 0.40,
      )
      ..cubicTo(
        cx - rx * 1.06,
        cy - ry * 0.04,
        cx - rx * 0.28,
        cy - ry * 0.70,
        cx,
        tipY,
      )
      ..close();

    // 1. Soft atmospheric halo / subtle drop shadow so translucent water reads cleanly
    canvas.save();
    canvas.translate(0, 5);
    canvas.drawPath(
      dropPath,
      Paint()
        ..color = const Color(0xFF0A1428).withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.restore();

    // 2. Translucent dielectric water body (clearer center, richer tinted rim)
    final bodyPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(cx - rx * 0.10, cy - ry * 0.10),
        max(rx, ry) * 1.15,
        [
          Colors.white.withValues(alpha: 0.14),
          note.color.withValues(alpha: 0.34),
          note.color.withValues(alpha: 0.66),
          Color.lerp(note.color, const Color(0xFF10203A), 0.30)!
              .withValues(alpha: 0.78),
        ],
        [0.0, 0.48, 0.82, 1.0],
      );
    canvas.drawPath(dropPath, bodyPaint);

    // 3. Refracted bottom-belly caustic lens glow (light focusing through water!)
    canvas.save();
    canvas.clipPath(dropPath);

    final causticCenter = Offset(cx + rx * 0.10, cy + ry * 0.48);
    final causticPaint = Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(
        causticCenter,
        rx * 0.78,
        [
          Colors.white.withValues(alpha: 0.65),
          Color.lerp(note.color, Colors.white, 0.55)!.withValues(alpha: 0.48),
          Colors.transparent,
        ],
        [0.0, 0.52, 1.0],
      );
    canvas.drawOval(
      Rect.fromCenter(
        center: causticCenter,
        width: rx * 1.45,
        height: ry * 0.85,
      ),
      causticPaint,
    );

    // Subtle dark upper-right internal shadow arc (realistic water refraction contrast)
    final internalShadowPaint = Paint()
      ..color = const Color(0xFF0B1830).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = rx * 0.16
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, cy + ry * 0.08),
        width: rx * 1.65,
        height: ry * 1.55,
      ),
      -pi * 0.35,
      pi * 0.48,
      false,
      internalShadowPaint,
    );

    // 4. Crisp upper-left glossy Fresnel specular crescent (primary light reflection)
    final specPath = Path()
      ..moveTo(cx - rx * 0.20, cy - ry * 0.66)
      ..quadraticBezierTo(
        cx - rx * 0.66,
        cy - ry * 0.14,
        cx - rx * 0.54,
        cy + ry * 0.30,
      )
      ..quadraticBezierTo(
        cx - rx * 0.38,
        cy - ry * 0.04,
        cx - rx * 0.14,
        cy - ry * 0.50,
      )
      ..close();

    canvas.drawPath(
      specPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx - rx * 0.25, cy - ry * 0.68),
          Offset(cx - rx * 0.55, cy + ry * 0.32),
          [
            Colors.white.withValues(alpha: 0.92),
            Colors.white.withValues(alpha: 0.45),
            Colors.white.withValues(alpha: 0.05),
          ],
          [0.0, 0.55, 1.0],
        ),
    );

    // Secondary crisp specular pin-dot near top-left shoulder
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - rx * 0.30, cy - ry * 0.34),
        width: rx * 0.22,
        height: ry * 0.34,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.88),
    );

    // Tiny lower-right exit sparkle
    canvas.drawCircle(
      Offset(cx + rx * 0.34, cy + ry * 0.44),
      rx * 0.09,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );

    canvas.restore();

    // 5. Sharp glass/water Fresnel outer rim (grazing-angle reflection)
    canvas.drawPath(
      dropPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx - rx, tipY),
          Offset(cx + rx, bottomY),
          [
            Colors.white.withValues(alpha: 0.85),
            note.color.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.72),
          ],
          [0.0, 0.5, 1.0],
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65,
    );
  }
}

class _TapShockwaveRing extends PositionComponent {
  final Color color;
  final double maxRadius;
  double _elapsed = 0;
  static const double _duration = 0.50;

  _TapShockwaveRing({
    required super.position,
    required this.color,
    required this.maxRadius,
  }) : super(anchor: Anchor.center, priority: 6);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / _duration).clamp(0.0, 1.0);
    final eased = Curves.easeOutCubic.transform(t);
    final currentRadius = 10.0 + (maxRadius - 10.0) * eased;
    final alpha = (1.0 - t) * 0.72;

    // Outer pastel tint ring
    canvas.drawCircle(
      Offset.zero,
      currentRadius,
      Paint()
        ..color = color.withValues(alpha: alpha * 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2 * (1.0 - t * 0.6),
    );
    // Inner crisp white water highlight ring
    canvas.drawCircle(
      Offset.zero,
      currentRadius * 0.86,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * (1.0 - t * 0.5),
    );
  }
}

class _RisingNoteGlyph extends PositionComponent {
  final Color color;
  final String glyph;
  double _elapsed = 0;
  static const double _duration = 0.90;

  _RisingNoteGlyph({
    required super.position,
    required this.color,
    required this.glyph,
  }) : super(anchor: Anchor.center, priority: 8);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position.y -= 58.0 * dt;
    position.x += sin(_elapsed * 7.0) * 14.0 * dt;
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / _duration).clamp(0.0, 1.0);
    final alpha = (1.0 - Curves.easeIn.transform(t)).clamp(0.0, 1.0);
    final painter = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontFamily: 'Quicksand',
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: Color.lerp(color, Colors.white, 0.35)!.withValues(alpha: alpha),
          shadows: [
            Shadow(
              color: Colors.white.withValues(alpha: alpha * 0.75),
              blurRadius: 10,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
  }
}
