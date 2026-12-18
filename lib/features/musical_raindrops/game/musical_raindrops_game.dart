import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../models/raindrop_note.dart';
import 'components/parallax_clouds_component.dart';
import 'components/raindrop_component.dart';
import 'components/rainy_sky_backdrop_component.dart';
import 'components/spring_pond_component.dart';

/// Soothing Flutter Flame pentatonic raindrop playground with a 1D spring-mass pond.
class MusicalRaindropsGame extends FlameGame
    with HasCollisionDetection, TapCallbacks {
  final void Function(RaindropNote note) onDropTap;
  final void Function(RaindropNote note)? onDropMerge;
  final void Function(double x) onPondHit;
  final void Function()? onEmptySkyTap;

  int maxDrops;
  double speedMultiplier;

  final Random _random = Random();
  final List<RaindropNote> _noteBag = [];
  double _spawnTimer = 0;
  double _windTime = 0;

  /// Smooth coherent ambient breeze shared across all falling raindrops.
  double get currentWindX =>
      sin(_windTime * 0.55) * 18.0 + sin(_windTime * 1.25) * 8.0;

  late final RainySkyBackdropComponent _backdrop;
  SpriteComponent? _illustratedBackdrop;
  late final ParallaxCloudsComponent _clouds;
  late final SpringPondComponent _pond;

  MusicalRaindropsGame({
    required this.onDropTap,
    required this.onPondHit,
    this.onDropMerge,
    this.onEmptySkyTap,
    this.maxDrops = 6,
    this.speedMultiplier = 1.0,
  });

  SpringPondComponent get pond => _pond;

  @override
  Color backgroundColor() => const Color(0xFF16223F);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _backdrop = RainySkyBackdropComponent()..updateViewport(size);
    _clouds = ParallaxCloudsComponent()..updateViewport(size);
    _pond = SpringPondComponent()..updateViewport(size);

    add(_backdrop);

    try {
      images.prefix = '';
      final bgImage = await images.load(
        'assets/modules/musical_raindrops/rain_backdrop.jpg',
      );
      _illustratedBackdrop = SpriteComponent(
        sprite: Sprite(bgImage),
        anchor: Anchor.center,
        priority: 0,
      )..opacity = 0.78;
      _layoutIllustratedBackdrop(size);
      add(_illustratedBackdrop!);
    } catch (_) {
      // Fallback gracefully to procedural-only backdrop if image fails to load
    }

    add(_clouds);
    add(_pond);

    // Stagger initial raindrops gently across the upper-to-mid sky
    for (var i = 0; i < maxDrops; i++) {
      _spawnRaindrop(
        initialY: size.y * (0.14 + (i / max(1, maxDrops)) * 0.44),
        startCondensing: false,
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
    if (!isLoaded) return;
    _backdrop.updateViewport(size);
    _layoutIllustratedBackdrop(size);
    _clouds.updateViewport(size);
    _pond.updateViewport(size);
    for (final drop in children.whereType<RaindropComponent>()) {
      drop.updateBounds(
        screenWidth: size.x,
        pondTopY: _pond.pondTopY,
        pondBottomY: max(_pond.pondTopY + 24.0, size.y - 16.0),
        speedMultiplier: speedMultiplier,
      );
    }
  }

  void updateSettings({
    required int maxDrops,
    required double speedMultiplier,
  }) {
    this.maxDrops = maxDrops;
    this.speedMultiplier = speedMultiplier;

    final activeDrops = children.whereType<RaindropComponent>().toList();
    for (final drop in activeDrops) {
      drop.updateBounds(
        screenWidth: size.x,
        pondTopY: _pond.pondTopY,
        pondBottomY: max(_pond.pondTopY + 24.0, size.y - 16.0),
        speedMultiplier: speedMultiplier,
      );
    }

    if (activeDrops.length > maxDrops) {
      for (var i = maxDrops; i < activeDrops.length; i++) {
        activeDrops[i].removeFromParent();
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isLoaded || size.x <= 0 || size.y <= 0) return;

    _windTime += dt.clamp(0.0, 0.05);

    final activeCount = children.whereType<RaindropComponent>().length;
    if (activeCount < maxDrops) {
      _spawnTimer += dt;
      if (_spawnTimer >= 0.45) {
        _spawnTimer = 0;
        _spawnRaindrop();
      }
    } else {
      _spawnTimer = 0;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    if (event.handled) return;

    final tapPos = event.localPosition;
    // If tapped anywhere inside the 2.5D pond area, ripple at the exact tap coordinates!
    if (tapPos.y >= _pond.pondTopY) {
      _pond.splashAt(tapPos.x, 75.0, y: tapPos.y);
      onPondHit(tapPos.x);
      return;
    }

    // Empty-sky tap: soft mist ripple + gentle radial breeze impulse to nearby drops
    add(_MistRippleComponent(position: tapPos.clone()));
    const breezeRadius = 230.0;
    for (final drop in children.whereType<RaindropComponent>()) {
      final delta = drop.position - tapPos;
      final dist = delta.length;
      if (dist > 1.0 && dist < breezeRadius) {
        final falloff = 1.0 - (dist / breezeRadius);
        final impulse = (delta / dist) * (135.0 * falloff);
        drop.applyImpulse(impulse);
      }
    }
    onEmptySkyTap?.call();
  }

  RaindropNote _nextNote() {
    if (_noteBag.isEmpty) {
      _noteBag.addAll(RaindropNote.values);
      _noteBag.shuffle(_random);
    }
    return _noteBag.removeLast();
  }

  void _spawnRaindrop({double? initialY, bool startCondensing = true}) {
    if (size.x <= 0 || size.y <= 0) return;

    // 2.5D depth plane: far drops (0.08) are slightly smaller and land near the top edge,
    // while near drops (0.88) are slightly larger and land in the foreground pond.
    final pondDepth = 0.08 + _random.nextDouble() * 0.80;
    final depthScale = 0.82 + pondDepth * 0.34;
    final radius = (23.0 + _random.nextDouble() * 6.0) * depthScale;
    final minX = 18.0 + radius;
    final maxX = max(minX + 1.0, size.x - 18.0 - radius);
    final x = minX + _random.nextDouble() * (maxX - minX);
    // Condense right under the pastel cloud canopy
    final y = initialY ?? (size.y * (0.10 + _random.nextDouble() * 0.06));

    final drop = RaindropComponent(
      note: _nextNote(),
      radius: radius,
      position: Vector2(x, y),
      screenWidth: size.x,
      pondTopY: _pond.pondTopY,
      pondBottomY: max(_pond.pondTopY + 24.0, size.y - 16.0),
      pondDepth: pondDepth,
      speedMultiplier: speedMultiplier,
      getWindX: () => currentWindX,
      startCondensing: startCondensing,
      onDropTap: (d) => onDropTap(d.note),
      onDropMerge: (d) => onDropMerge?.call(d.note),
      onPondHit: (_, hitX, hitY, impulse) {
        _pond.splashAt(hitX, impulse, y: hitY);
        onPondHit(hitX);
      },
    );
    add(drop);
  }
}

class _MistRippleComponent extends PositionComponent {
  double _elapsed = 0;
  static const double _duration = 0.6;

  _MistRippleComponent({required super.position})
      : super(anchor: Anchor.center, priority: 4);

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
    final eased = Curves.easeOut.transform(t);
    final radius = 10.0 + 78.0 * eased;
    final alpha = (1.0 - t) * 0.38;

    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = AppColors.softSky.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * (1.0 - t * 0.5),
    );
  }
}
