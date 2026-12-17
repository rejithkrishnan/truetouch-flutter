import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks tapped raindrops in the current Musical Raindrops session.
final musicalRaindropsScoreProvider = StateProvider.autoDispose<int>((ref) => 0);

/// Bumped whenever Musical Raindrops settings change so an active game refreshes live.
final musicalRaindropsSettingsVersionProvider = StateProvider<int>((ref) => 0);
