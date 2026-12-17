import 'package:flutter/material.dart';

/// Vector shapes spawned in the Starry Sky module.
enum SkyShapeType {
  circle('circle', 'Circle'),
  star('star', 'Star'),
  heart('heart', 'Heart'),
  triangle('triangle', 'Triangle'),
  square('square', 'Square'),
  diamond('diamond', 'Diamond');

  final String key;
  final String fallbackName;

  const SkyShapeType(this.key, this.fallbackName);
}

/// Dreamy nocturnal starlight color tokens harmonized with the twilight sky.
enum SkyColorToken {
  yellow('yellow', 'Yellow', Color(0xFFFFD875)),
  coral('coral', 'Red', Color(0xFFE88B9C)),
  mint('mint', 'Green', Color(0xFF7ED9B8)),
  blue('blue', 'Blue', Color(0xFF82B3FF)),
  lavender('lavender', 'Purple', Color(0xFFC5A3F0)),
  peach('peach', 'Orange', Color(0xFFF5AD82));

  final String key;
  final String fallbackName;
  final Color color;

  const SkyColorToken(this.key, this.fallbackName, this.color);
}

/// Data pairing for a single glowing sky shape.
class SkyShapeSpec {
  final SkyShapeType shape;
  final SkyColorToken colorToken;

  const SkyShapeSpec(this.shape, this.colorToken);
}
