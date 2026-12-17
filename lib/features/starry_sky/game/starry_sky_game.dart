import 'dart:math';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/particles.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/sky_shape.dart';
import 'components/farmland_parallax_component.dart';
import 'components/night_sky_backdrop.dart';
import 'components/shockwave_ring_component.dart';
import 'components/sky_shape_component.dart';
import 'components/starfield_component.dart';

/// Magical endless fantasy farmland night sky with physics-driven shapes.
class StarrySkyGame extends FlameGame with HasCollisionDetection, TapCallbacks {
  final void Function(SkyShapeSpec spec) onShapePop;
  final void Function()? onEmptySkyTap;

  final Random _random = Random();
  final List<SkyShapeSpec> _pool = [];

  int maxShapes;
  double speedMultiplier;
  bool inOrder;

  late final NightSkyBackdropComponent _backdrop;
  SpriteComponent? _illustratedBackdrop;
  late final StarfieldComponent _starfield;
  late final FarmlandParallaxComponent _farmland;

  StarrySkyGame({
    required this.onShapePop,
    this.onEmptySkyTap,
    this.maxShapes = 5,
    this.speedMultiplier = 1.0,
    this.inOrder = false,
  });

  @override
  Color backgroundColor() => const Color(0xFF0C122B);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _backdrop = NightSkyBackdropComponent()..updateViewport(size);
    _starfield = StarfieldComponent()..updateViewport(size);
    _farmland = FarmlandParallaxComponent()..updateViewport(size);

    add(_backdrop);

    try {
      images.prefix = '';
      final bgImage = await images.load(
        'assets/modules/starry_sky/sky_backdrop.jpg',
      );
      _illustratedBackdrop = SpriteComponent(
        sprite: Sprite(bgImage),
        anchor: Anchor.center,
        priority: 0,
      )..opacity = 0.55;
      _layoutIllustratedBackdrop(size);
      add(_illustratedBackdrop!);
    } catch (_) {
      // Fallback gracefully to procedural-only backdrop if image fails to load
    }

    add(_starfield);
    add(_farmland);

    for (int i = 0; i < maxShapes; i++) {
      _spawnShape(
        initialY: size.y * 0.20 + (i / max(1, maxShapes - 1)) * (size.y * 0.50),
      );
    }
  }

  void _layoutIllustratedBackdrop(Vector2 viewport) {
    final bg = _illustratedBackdrop;
    if (bg == null || viewport.x <= 0 || viewport.y <= 0) return;
    final src = bg.sprite?.srcSize;
    if (src == null || src.x <= 0 || src.y <= 0) return;
    final scale = max(viewport.x / src.x, viewport.y / src.y);
    bg
      ..size = Vector2(src.x * scale, src.y * scale)
      ..position = Vector2(viewport.x / 2, viewport.y / 2);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      _backdrop.updateViewport(size);
      _layoutIllustratedBackdrop(size);
      _starfield.updateViewport(size);
      _farmland.updateViewport(size);
    }
  }

  void updateSettings({
    required int maxShapes,
    required double speedMultiplier,
    required bool inOrder,
  }) {
    this.maxShapes = maxShapes;
    this.speedMultiplier = speedMultiplier;
    this.inOrder = inOrder;

    _pool.clear();
    for (final s in children.whereType<SkyShapeComponent>().toList()) {
      s.removeFromParent();
    }
    for (int i = 0; i < maxShapes; i++) {
      _spawnShape(
        initialY: size.y * 0.20 + (i / max(1, maxShapes - 1)) * (size.y * 0.50),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    final activeCount = children.whereType<SkyShapeComponent>().length;
    if (activeCount < maxShapes) {
      _spawnShape();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    // Acknowledge empty-sky taps with a soft stardust ripple
    final tapPos = event.canvasPosition;
    add(ShockwaveRingComponent(position: tapPos, color: AppColors.goldenSunbeam, maxRadius: 75));
    add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: 10,
          lifespan: 0.45,
          generator: (i) {
            final ang = _random.nextDouble() * 2 * pi;
            final spd = _random.nextDouble() * 60 + 20;
            return AcceleratedParticle(
              speed: Vector2(cos(ang) * spd, sin(ang) * spd),
              position: tapPos.clone(),
              child: CircleParticle(
                radius: 2.2,
                paint: Paint()..color = AppColors.goldenSunbeam.withValues(alpha: 0.8),
              ),
            );
          },
        ),
      )..priority = 4,
    );
    onEmptySkyTap?.call();
  }

  void _handleShapeTap(SkyShapeComponent tapped) {
    // Expand starlight shockwave ring & push nearby shapes gently
    add(
      ShockwaveRingComponent(
        position: tapped.position.clone(),
        color: tapped.spec.colorToken.color,
        maxRadius: 150,
      ),
    );
    for (final other in children.whereType<SkyShapeComponent>()) {
      if (other == tapped) continue;
      final delta = other.position - tapped.position;
      final dist = delta.length;
      if (dist > 1 && dist < 260) {
        final push = (delta / dist) * (190.0 * (1.0 - dist / 260.0));
        other.applyImpulse(push);
      }
    }
    onShapePop(tapped.spec);
  }

  void _spawnShape({double? initialY}) {
    if (size.x == 0 || size.y == 0) return;

    if (_pool.isEmpty) {
      if (inOrder) {
        for (int i = 0; i < SkyShapeType.values.length; i++) {
          final shape = SkyShapeType.values[i];
          final color = SkyColorToken.values[i % SkyColorToken.values.length];
          _pool.add(SkyShapeSpec(shape, color));
        }
      } else {
        for (final shape in SkyShapeType.values) {
          for (final color in SkyColorToken.values) {
            _pool.add(SkyShapeSpec(shape, color));
          }
        }
        _pool.shuffle(_random);
      }
    }

    final spec = inOrder ? _pool.removeAt(0) : _pool.removeLast();
    final radius = 46.0 + _random.nextDouble() * 14.0;
    final xPos = (radius + 20) + _random.nextDouble() * max(1.0, size.x - (radius + 20) * 2);
    // Spawn anywhere across the lower bottom band (rising from the farmland horizon)
    final yPos = initialY ?? (size.y * (0.76 + _random.nextDouble() * 0.22));

    add(
      SkyShapeComponent(
        spec: spec,
        radius: radius,
        position: Vector2(xPos, yPos),
        screenWidth: size.x,
        screenHeight: size.y,
        speedMultiplier: speedMultiplier,
        onShapeTap: _handleShapeTap,
      ),
    );
  }
}
