import 'package:flutter_riverpod/flutter_riverpod.dart';

final starrySkyScoreProvider = StateProvider.autoDispose<int>((ref) => 0);

/// Bumped whenever Starry Sky settings change so an active game refreshes live.
final starrySkySettingsVersionProvider = StateProvider<int>((ref) => 0);
