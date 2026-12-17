import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/screen_time_overlay.dart';

class TrueTouchApp extends ConsumerStatefulWidget {
  const TrueTouchApp({super.key});

  @override
  ConsumerState<TrueTouchApp> createState() => _TrueTouchAppState();
}

class _TrueTouchAppState extends ConsumerState<TrueTouchApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audioService = ref.read(audioServiceProvider);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      audioService.pauseForBackground();
    } else if (state == AppLifecycleState.resumed) {
      audioService.resumeFromBackground();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'TrueTouch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            const ScreenTimeOverlay(),
          ],
        );
      },
    );
  }
}
