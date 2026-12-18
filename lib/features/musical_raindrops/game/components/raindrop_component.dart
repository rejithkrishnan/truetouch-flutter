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
/// - Tap-to-splash pentatonic note OR hold/drag & two-finger pinch/stretch
/// - Spring-coupled liquid drag with internal water slosh, directional deformation,
///   and trailing micro-droplet wake beads
/// - Capillary surface-tension wobble (Rayleigh oscillation)
/// - Translucent Fresnel glass/water optics & internal bottom caustic lens glow
class RaindropComponent extends PositionComponent
    with CollisionCallbacks, TapCallbacks, DragCallbacks {
  final RaindropNote note;
  final double radius;
  double screenWidth;
  double pondTopY;
  double pondBottomY;
  final double pondDepth; // 0.08 (far pond edge) .. 0.88 (near foreground)
  double speedMultiplier;
  final double Function() getWindX;
  final void Function(RaindropComponent drop) onDropTap;
  final void Function(RaindropComponent drop, double x, double y, double impulse) onPondHit;
  final void Function(RaindropComponent drop)? onDropMerge;

  final Random _random = Random();
  late Vector2 velocity;

  // Mass proxy (normalized around radius = 28px)
  late double _mass;

  // Cloud condensation phase (swells on cloud edge before detaching)
  bool _isCondensing;
  double _condenseProgress;
  final double _condenseDuration = 0.34;

  // Capillary surface-tension oscillator (Rayleigh n=2 mode)
  double _wobble = 0.0;
  double _wobbleVel = 0.0;
  late double _wobbleFreq;

  // Touch / Drag / Pinch state
  bool _isTouching = false;
  final Map<int, Vector2> _dragPointers = {};
  Vector2? _dragAnchorWorld;
  double? _prevPinchDist;
  double _pinchScale = 1.0; // 0.65..1.75
  double _pinchStretchAngle = 0.0;
  double _pinchStretchAmount = 0.0;

  // Internal water slosh (shifts caustic + deforms Bezier contour when dragged)
  Vector2 _sloshOffset = Vector2.zero();
  Vector2 _sloshVel = Vector2.zero();
  double _dragWakeTimer = 0.0;

  // Delicate falling vapor trail positions (in world coordinates)
  final List<Vector2> _trail = [];
  double _trailSampleTimer = 0.0;

  double _time = 0.0;
  final double _phaseOffset;
  bool _isTapped = false;
  bool _reachedPond = false;
  bool _isMerged = false;

  RaindropComponent({
    required this.note,
    required this.radius,
    required Vector2 position,
    required this.screenWidth,
    required this.pondTopY,
    required this.pondBottomY,
    required this.pondDepth,
    required this.getWindX,
    required this.onDropTap,
    required this.onPondHit,
    this.onDropMerge,
    this.speedMultiplier = 1.0,
    bool startCondensing = true,
    int? priority,
  })  : _phaseOffset = Random().nextDouble() * pi * 2,
        _isCondensing = startCondensing,
        _condenseProgress = startCondensing ? 0.0 : 1.0,
        super(
          position: position,
          size: Vector2(radius * 2.2, radius * 2.7),
          anchor: Anchor.center,
          priority: priority ?? (5 + (pondDepth * 4).round()),
        ) {
    _mass = pow(radius / 28.0, 2).toDouble().clamp(0.7, 1.6);
    // Smaller drops oscillate faster due to higher surface-tension-to-mass ratio
    _wobbleFreq = 12.0 / sqrt(_mass);

    if (startCondensing) {
      velocity = Vector2.zero();
      scale.setAll(0.18);
    } else {
      final initVy = (76.0 + _random.nextDouble() * 24.0) * speedMultiplier;
      velocity = Vector2((_random.nextDouble() - 0.5) * 14.0, initVy);
      scale.setAll(1.0);
    }
  }

  @override
  bool get isDragged => _dragPointers.isNotEmpty;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(
      CircleHitbox(
        radius: radius * 1.25, // Generous toddler tap & grab target
        anchor: Anchor.center,
        position: Vector2(size.x * 0.5, size.y * 0.56),
      ),
    );
  }

  void updateBounds({
    required double screenWidth,
    required double pondTopY,
    required double pondBottomY,
    required double speedMultiplier,
  }) {
    this.screenWidth = screenWidth;
    this.pondTopY = pondTopY;
    this.pondBottomY = pondBottomY;
    this.speedMultiplier = speedMultiplier;
  }

  /// Target 2.5D landing Y inside the pond plane based on [pondDepth].
  double get _targetLandingY {
    final span = max(20.0, pondBottomY - pondTopY);
    return pondTopY + pondDepth.clamp(0.05, 0.92) * span;
  }

  /// Applies an external wind/breeze impulse and excites liquid surface wobble.
  void applyImpulse(Vector2 impulse) {
    if (_isTapped || _reachedPond || isDragged) return;
    if (_isCondensing) {
      _isCondensing = false;
      _condenseProgress = 1.0;
      scale.setAll(1.0);
    }
    velocity += impulse / _mass;
    _exciteWobble((impulse.length / 160.0).clamp(0.08, 0.35));
  }

  void _exciteWobble(double amount) {
    _wobbleVel = (_wobbleVel + amount * _wobbleFreq).clamp(-6.5, 6.5);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_isTapped || _reachedPond || _isMerged) return;

    final safeDt = dt.clamp(0.0, 0.04);
    _time += safeDt;

    // 1. Condensation phase: swell gently on the cloud bottom before detaching
    if (_isCondensing && !isDragged) {
      _condenseProgress += safeDt / _condenseDuration;
      final t = _condenseProgress.clamp(0.0, 1.0);
      final eased = Curves.easeOutCubic.transform(t);
      scale.setValues(0.18 + 0.78 * eased, 0.22 + 0.86 * eased);
      position.y += 10.0 * safeDt * eased;

      if (_condenseProgress >= 1.0) {
        _isCondensing = false;
        scale.setAll(1.0);
        velocity.y = 26.0 * speedMultiplier;
        _exciteWobble(0.28);
      }
      return;
    }

    final prevVel = velocity.clone();

    if (isDragged && _dragAnchorWorld != null) {
      // 2a. Spring-coupled liquid drag physics (surface-tension tether to finger)
      final displacement = _dragAnchorWorld! - position;
      const dragStiffness = 220.0;
      const dragDamping = 21.0;
      final accel = (displacement * dragStiffness - velocity * dragDamping) / _mass;
      velocity += accel * safeDt;
      velocity.x = velocity.x.clamp(-620.0, 620.0);
      velocity.y = velocity.y.clamp(-620.0, 620.0);
      position += velocity * safeDt;

      // Shed tiny translucent water beads when dragged briskly
      final speed = velocity.length;
      if (speed > 170.0) {
        _dragWakeTimer += safeDt;
        if (_dragWakeTimer >= 0.045) {
          _dragWakeTimer = 0.0;
          _spawnDragWakeBead();
        }
      }
    } else {
      // 2b. True Gravity + Quadratic Aerodynamic Drag
      final gravity = 210.0 * speedMultiplier * speedMultiplier;
      final terminalVy = (102.0 + (_mass - 1.0) * 32.0) * speedMultiplier;
      final dragCoeffY = (gravity * _mass) / max(1.0, terminalVy * terminalVy);

      final ay = gravity - (dragCoeffY * velocity.y * velocity.y.abs()) / _mass;

      final windX = (getWindX() + sin(_time * 1.9 + _phaseOffset) * 14.0) *
          speedMultiplier;
      final relVx = windX - velocity.x;
      final ax = (relVx * 2.2) / _mass;

      velocity.x += ax * safeDt;
      velocity.y += ay * safeDt;

      velocity.x = velocity.x.clamp(-420.0, 420.0);
      velocity.y = velocity.y.clamp(-420.0, terminalVy * 2.2);

      position += velocity * safeDt;
    }

    // 3. Internal water slosh spring-damper driven by acceleration (-dv/dt)
    final dv = (velocity - prevVel) / max(0.004, safeDt);
    const sloshStiffness = 140.0;
    const sloshDamping = 10.5;
    final sloshAcc =
        (-dv * 0.028) - (_sloshOffset * sloshStiffness) - (_sloshVel * sloshDamping);
    _sloshVel += sloshAcc * safeDt;
    _sloshOffset += _sloshVel * safeDt;
    if (_sloshOffset.length > 0.45) {
      _sloshOffset = _sloshOffset.normalized() * 0.45;
    }

    // Gently relax pinch stretch when single-finger or released
    if (_dragPointers.length < 2) {
      _pinchStretchAmount += (0.0 - _pinchStretchAmount) * (8.0 * safeDt).clamp(0.0, 1.0);
    }

    // 4. Capillary surface-tension harmonic oscillator (liquid wobble)
    final microDrive = sin(_time * _wobbleFreq * 0.55 + _phaseOffset) * 0.012;
    final wobbleAcc =
        -(_wobbleFreq * _wobbleFreq) * (_wobble - microDrive) -
        3.6 * _wobbleVel;
    _wobbleVel += wobbleAcc * safeDt;
    _wobble = (_wobble + _wobbleVel * safeDt).clamp(-0.26, 0.26);

    // 5. Velocity-aligned tilt (or pinch stretch angle when pinching with 2 fingers)
    final double targetAngle;
    if (_dragPointers.length >= 2 && _pinchStretchAmount > 0.02) {
      targetAngle = _pinchStretchAngle.clamp(-0.6, 0.6);
    } else if (isDragged) {
      targetAngle = (-velocity.x * 0.0011).clamp(-0.45, 0.45);
    } else {
      targetAngle = atan2(-velocity.x, max(45.0, velocity.y)).clamp(-0.42, 0.42);
    }
    angle += (targetAngle - angle) * (10.0 * safeDt).clamp(0.0, 1.0);

    // Smoothly apply pinch scale to component scale
    final targetScale = _pinchScale * (_isTouching ? 1.07 : 1.0);
    final currScale = scale.x + (targetScale - scale.x) * (14.0 * safeDt).clamp(0.0, 1.0);
    scale.setAll(currScale);

    // 6. Sample faint falling vapor trail
    _trailSampleTimer += safeDt;
    if (_trailSampleTimer >= 0.045) {
      _trailSampleTimer = 0.0;
      _trail.insert(0, position.clone());
      if (_trail.length > 5) {
        _trail.removeLast();
      }
    }

    // 7. Soft bounce off left/right screen margins with liquid wobble
    final effRadius = radius * _pinchScale;
    if (position.x - effRadius < 10) {
      position.x = 10 + effRadius;
      velocity.x = velocity.x.abs() * 0.45;
      _exciteWobble(0.20);
    } else if (position.x + effRadius > screenWidth - 10) {
      position.x = screenWidth - 10 - effRadius;
      velocity.x = -velocity.x.abs() * 0.45;
      _exciteWobble(0.20);
    }

    // Prevent dragging above the top sky
    if (position.y - effRadius < 24) {
      position.y = 24 + effRadius;
      if (velocity.y < 0) velocity.y *= -0.3;
    }

    // 8. Reached the 2.5D pond landing plane (skip auto-splash while held by finger
    // so toddlers can drag/dunk a drop anywhere inside the 2.5D pond surface)
    final landingY = isDragged ? pondBottomY + 8.0 : _targetLandingY;
    if (position.y + effRadius * 0.55 >= landingY) {
      _splashIntoPondAt(position.y.clamp(pondTopY + 4.0, pondBottomY));
    }
  }

  void _splashIntoPondAt(double impactY) {
    _reachedPond = true;
    _dragPointers.clear();
    final impulse = (velocity.y.abs() * 1.15 * _mass * _pinchScale).clamp(55.0, 210.0);
    _spawnPondImpactSplash(impactY);
    onPondHit(this, position.x, impactY, impulse);
    removeFromParent();
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (_isTapped || _reachedPond || _isMerged || _isCondensing) return;
    if (other is! RaindropComponent ||
        other._isTapped ||
        other._reachedPond ||
        other._isMerged ||
        other._isCondensing) {
      return;
    }

    // Coalescence: when a dragged drop touches another drop, merge into a bigger drop!
    if (isDragged || other.isDragged) {
      // Let the dragged drop (or larger drop if both dragged) absorb the other
      final shouldAbsorbOther =
          (isDragged && !other.isDragged) ||
          (isDragged == other.isDragged &&
              (radius * _pinchScale) >= (other.radius * other._pinchScale));
      if (shouldAbsorbOther && _pinchScale < 2.15) {
        _coalesceWith(other);
        return;
      }
      if (!shouldAbsorbOther && other._pinchScale < 2.15) {
        return; // Let the other drop handle absorption cleanly
      }
    }

    final delta = position - other.position;
    final dist = delta.length;
    if (dist <= 0.001) return;

    final normal = delta / dist;
    final minDist = (radius * _pinchScale) * 0.92 + (other.radius * other._pinchScale) * 0.92;
    final overlap = minDist - dist;
    if (overlap > 0) {
      final totalMass = _mass + other._mass;
      position += normal * (overlap * (other._mass / totalMass));
    }

    final relVel = velocity - other.velocity;
    final velAlongNormal = relVel.dot(normal);
    if (velAlongNormal < 0) {
      const restitution = 0.36;
      final invMassSum = (1.0 / _mass) + (1.0 / other._mass);
      final j = -(1.0 + restitution) * velAlongNormal / invMassSum;
      velocity += normal * (j / _mass);
      other.velocity -= normal * (j / other._mass);

      final wobbleKick = (-velAlongNormal / 140.0).clamp(0.08, 0.30);
      _exciteWobble(wobbleKick);
      other._exciteWobble(wobbleKick);

      if (-velAlongNormal > 35.0) {
        _spawnCollisionMist((position + other.position) * 0.5);
      }
    }
  }

  // ── Tap Callbacks (Tap-to-Pop) ────────────────────────────────────────────

  @override
  void onTapDown(TapDownEvent event) {
    if (_isTapped || _reachedPond || _isMerged) return;
    event.handled = true;
    _isTouching = true;
    _exciteWobble(0.14);
  }

  void _coalesceWith(RaindropComponent other) {
    other._isMerged = true;
    other._dragPointers.clear();

    final r1 = radius * _pinchScale;
    final r2 = other.radius * other._pinchScale;
    // Area-conserving 2D droplet coalescence: R_new = sqrt(R1^2 + R2^2)
    final mergedRadius = sqrt(r1 * r1 + r2 * r2);
    _pinchScale = (mergedRadius / radius).clamp(0.65, 2.2);

    // Update mass & slower heavy capillary oscillation frequency
    _mass = pow((radius * _pinchScale) / 28.0, 2).toDouble().clamp(0.7, 3.8);
    _wobbleFreq = 12.0 / sqrt(_mass);

    // Strong Rayleigh surface-tension jiggle + internal slosh kick
    _exciteWobble(0.45);
    final contactDir = (other.position - position);
    if (contactDir.length2 > 1.0) {
      _sloshVel += contactDir.normalized() * 1.8;
    }

    final midPoint = (position + other.position) * 0.5;
    _spawnCollisionMist(midPoint);
    parent?.add(
      _TapShockwaveRing(
        position: midPoint,
        color: note.color,
        maxRadius: radius * _pinchScale * 1.45,
      ),
    );

    other.removeFromParent();
    onDropMerge?.call(this);
  }

  @override
  void onTapUp(TapUpEvent event) {
    _isTouching = false;
    if (_isTapped || _reachedPond || isDragged) return;
    event.handled = true;
    _triggerPop();
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    _isTouching = false;
  }

  // ── Drag & Multi-Touch Pinch Callbacks ────────────────────────────────────

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (_isTapped || _reachedPond) return;
    event.handled = true;
    _isTouching = false;
    _isCondensing = false;
    _condenseProgress = 1.0;

    // Store pointer in parent (game world) coordinates
    final worldPt = position + (event.localPosition - size / 2);
    _dragPointers[event.pointerId] = worldPt;
    _updateDragAnchorAndPinch();
    _exciteWobble(0.20);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    if (_isTapped || _reachedPond) return;
    final ptr = _dragPointers[event.pointerId];
    if (ptr == null) return;
    ptr.add(event.localDelta);
    _updateDragAnchorAndPinch();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _dragPointers.remove(event.pointerId);
    _prevPinchDist = null;
    if (_dragPointers.isNotEmpty) {
      _updateDragAnchorAndPinch();
    } else {
      _dragAnchorWorld = null;
      // If released while inside the 2.5D pond area, splash right where it was dropped!
      if (position.y >= pondTopY + 4.0 && !_isTapped && !_reachedPond && !_isMerged) {
        _splashIntoPondAt(position.y.clamp(pondTopY + 4.0, pondBottomY));
        return;
      }
      _exciteWobble(0.26);
    }
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _dragPointers.remove(event.pointerId);
    _prevPinchDist = null;
    if (_dragPointers.isNotEmpty) {
      _updateDragAnchorAndPinch();
    } else {
      _dragAnchorWorld = null;
    }
  }

  void _updateDragAnchorAndPinch() {
    if (_dragPointers.isEmpty) return;
    final pts = _dragPointers.values.toList();
    if (pts.length == 1) {
      _dragAnchorWorld = pts.first.clone();
      _prevPinchDist = null;
      return;
    }

    // Two or more fingers: pinch/stretch & midpoint anchor
    final p0 = pts[0];
    final p1 = pts[1];
    _dragAnchorWorld = (p0 + p1) * 0.5;

    final delta = p1 - p0;
    final dist = max(12.0, delta.length);
    if (_prevPinchDist != null && _prevPinchDist! > 1.0) {
      final ratio = dist / _prevPinchDist!;
      final nextScale = (_pinchScale * ratio).clamp(0.65, 1.75);
      final scaleDelta = (nextScale - _pinchScale).abs();
      _pinchScale = nextScale;
      if (scaleDelta > 0.005) {
        _exciteWobble((scaleDelta * 3.5).clamp(0.05, 0.25));
      }
      _pinchStretchAmount = ((ratio - 1.0).abs() * 4.5).clamp(0.0, 0.25);
      _pinchStretchAngle = atan2(delta.y, delta.x) * 0.35;
    }
    _prevPinchDist = dist;
  }

  void _triggerPop() {
    _isTapped = true;
    _dragPointers.clear();
    _spawnTapLiquidBurst();
    _spawnShockwave();
    _spawnRisingNoteGlyph();
    onDropTap(this);
    removeFromParent();
  }

  void _spawnDragWakeBead() {
    final parentComp = parent;
    if (parentComp == null) return;
    final behindDir = velocity.length2 > 1.0 ? -velocity.normalized() : Vector2(0, -1);
    final spawnPos = position + behindDir * (radius * 0.7 * _pinchScale);
    parentComp.add(
      ParticleSystemComponent(
        position: spawnPos,
        priority: 4,
        particle: Particle.generate(
          count: 2,
          lifespan: 0.42,
          generator: (i) {
            final jitter = Vector2(
              (_random.nextDouble() - 0.5) * 32,
              (_random.nextDouble() - 0.5) * 32,
            );
            final r = 1.8 + _random.nextDouble() * 2.0;
            return AcceleratedParticle(
              acceleration: Vector2(0, 260),
              speed: behindDir * (18 + _random.nextDouble() * 24) + jitter,
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final alpha = (1.0 - particle.progress).clamp(0.0, 1.0);
                  canvas.drawCircle(
                    Offset.zero,
                    r * (1.0 - particle.progress * 0.4),
                    Paint()..color = note.color.withValues(alpha: alpha * 0.55),
                  );
                  canvas.drawCircle(
                    Offset(-r * 0.25, -r * 0.25),
                    r * 0.3,
                    Paint()..color = Colors.white.withValues(alpha: alpha * 0.85),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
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
            final r = (2.0 + _random.nextDouble() * 3.8) * _pinchScale.clamp(0.8, 1.3);
            final tint = i % 3 == 0 ? Colors.white : note.color;
            return AcceleratedParticle(
              acceleration: Vector2(0, 340),
              speed: Vector2(cos(theta) * speed, sin(theta) * speed - 45),
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final alpha = (1.0 - particle.progress).clamp(0.0, 1.0);
                  final currR = r * (1.0 - particle.progress * 0.45);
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

  void _spawnPondImpactSplash(double impactY) {
    final parentComp = parent;
    if (parentComp == null) return;

    parentComp.add(
      ParticleSystemComponent(
        position: Vector2(position.x, impactY),
        priority: 9,
        particle: Particle.generate(
          count: 10,
          lifespan: 0.48,
          generator: (i) {
            final t = i / 9.0;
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

    parentComp.add(
      ParticleSystemComponent(
        position: Vector2(position.x, impactY + 2),
        priority: 9,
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
        maxRadius: radius * 2.5 * _pinchScale,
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
    // Render delicate falling vapor wake behind the droplet
    if (!_isCondensing && _trail.length >= 2) {
      canvas.save();
      canvas.translate(size.x * 0.5, size.y * 0.5);
      canvas.rotate(-angle);
      for (var i = 0; i < _trail.length; i++) {
        final offset = _trail[i] - position;
        final frac = 1.0 - (i / _trail.length);
        final beadR = (2.0 + radius * 0.04) * frac;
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

    // Aerodynamic flattening + capillary wobble + drag/pinch liquid stretch
    final speedFlatten = ((velocity.y - 70.0) / 260.0).clamp(-0.06, 0.12);
    final dragStretch = isDragged ? (velocity.length / 700.0).clamp(0.0, 0.22) : 0.0;
    final rx = radius *
        (1.0 + _wobble * 0.52 + speedFlatten * 0.35 - dragStretch * 0.35 + _pinchStretchAmount * 0.45);
    final ry = radius *
        (1.0 - _wobble * 0.42 - speedFlatten * 0.25 + dragStretch * 0.55 - _pinchStretchAmount * 0.25);

    // Internal slosh shifts the bottom belly & caustic slightly with inertia
    final sloshX = _sloshOffset.x * radius * 0.48;
    final sloshY = _sloshOffset.y * radius * 0.32;

    // Organic liquid teardrop: tapered tail at top, fuller heavy bottom belly
    final tipY = cy - ry * 1.32 - sloshY * 0.3;
    final bottomY = cy + ry * 0.90 + sloshY * 0.45;
    final dropPath = Path()
      ..moveTo(cx - sloshX * 0.35, tipY)
      ..cubicTo(
        cx + rx * 0.28 + sloshX * 0.2,
        cy - ry * 0.70,
        cx + rx * 1.06 + sloshX * 0.5,
        cy - ry * 0.04 + sloshY * 0.2,
        cx + rx * 0.98 + sloshX * 0.65,
        cy + ry * 0.40 + sloshY * 0.3,
      )
      ..cubicTo(
        cx + rx * 0.92 + sloshX * 0.55,
        cy + ry * 0.78 + sloshY * 0.4,
        cx + rx * 0.50 + sloshX * 0.35,
        bottomY,
        cx + sloshX * 0.25,
        bottomY,
      )
      ..cubicTo(
        cx - rx * 0.50 + sloshX * 0.35,
        bottomY,
        cx - rx * 0.92 + sloshX * 0.55,
        cy + ry * 0.78 + sloshY * 0.4,
        cx - rx * 0.98 + sloshX * 0.65,
        cy + ry * 0.40 + sloshY * 0.3,
      )
      ..cubicTo(
        cx - rx * 1.06 + sloshX * 0.5,
        cy - ry * 0.04 + sloshY * 0.2,
        cx - rx * 0.28 + sloshX * 0.2,
        cy - ry * 0.70,
        cx - sloshX * 0.35,
        tipY,
      )
      ..close();

    // 1. Soft atmospheric halo / drop shadow (brighter when held/dragged)
    if (isDragged || _isTouching) {
      canvas.drawPath(
        dropPath,
        Paint()
          ..color = note.color.withValues(alpha: 0.38)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    } else {
      canvas.save();
      canvas.translate(0, 5);
      canvas.drawPath(
        dropPath,
        Paint()
          ..color = const Color(0xFF0A1428).withValues(alpha: 0.20)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.restore();
    }

    // 2. Translucent dielectric water body
    final bodyPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(cx - rx * 0.10 + sloshX * 0.3, cy - ry * 0.10 + sloshY * 0.3),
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

    // 3. Refracted bottom-belly caustic lens glow (shifts with liquid slosh!)
    canvas.save();
    canvas.clipPath(dropPath);

    final causticCenter = Offset(cx + rx * 0.10 + sloshX * 0.8, cy + ry * 0.48 + sloshY * 0.6);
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

    final internalShadowPaint = Paint()
      ..color = const Color(0xFF0B1830).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = rx * 0.16
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx + sloshX * 0.2, cy + ry * 0.08 + sloshY * 0.2),
        width: rx * 1.65,
        height: ry * 1.55,
      ),
      -pi * 0.35,
      pi * 0.48,
      false,
      internalShadowPaint,
    );

    // 4. Crisp upper-left glossy Fresnel specular crescent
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

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - rx * 0.30, cy - ry * 0.34),
        width: rx * 0.22,
        height: ry * 0.34,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.88),
    );

    canvas.drawCircle(
      Offset(cx + rx * 0.34 + sloshX * 0.4, cy + ry * 0.44 + sloshY * 0.4),
      rx * 0.09,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );

    canvas.restore();

    // 5. Sharp glass/water Fresnel outer rim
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

    canvas.drawCircle(
      Offset.zero,
      currentRadius,
      Paint()
        ..color = color.withValues(alpha: alpha * 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2 * (1.0 - t * 0.6),
    );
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
