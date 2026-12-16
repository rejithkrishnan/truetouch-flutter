import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trutouch/app.dart';
import 'package:trutouch/core/providers.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const TrueTouchApp(),
      ),
    );
    // Router takes a frame to resolve, then advance past SplashScreen's 3s timer.
    await tester.pump();
    expect(find.byType(TrueTouchApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    // Unmount widget tree and flush any short timers (flutter_animate, AudioService fade).
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
