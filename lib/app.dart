import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/presentation/providers/access_provider.dart';
import 'features/auth/presentation/screens/access_gate_screen.dart';
import 'shell/presentation/home_shell.dart';

/// Root Flutter widget configured for full Arabic RTL localization,
/// persistent Light/Dark themes, privacy access gating, and clean frame
/// recovery when resuming from background on iOS Safari PWA & native mobile.
class AlIsraaSmartSwapApp extends ConsumerStatefulWidget {
  const AlIsraaSmartSwapApp({super.key});

  @override
  ConsumerState<AlIsraaSmartSwapApp> createState() =>
      _AlIsraaSmartSwapAppState();
}

class _AlIsraaSmartSwapAppState extends ConsumerState<AlIsraaSmartSwapApp>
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
    if (state == AppLifecycleState.resumed) {
      // Ensure CanvasKit / Skia immediately paints a fresh frame after iOS resume.
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isLocked = ref.watch(accessProvider.select((s) => s.isLocked));

    return MaterialApp(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'KW'),
      supportedLocales: const <Locale>[Locale('ar', 'KW'), Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.buildLightTheme(),
      darkTheme: AppTheme.buildDarkTheme(),
      themeMode: themeMode,
      // Switch themes in 1 crisp frame instead of 12 interpolated frames of
      // Arabic text re-shaping (prevents multi-second stalls on iOS Web/CanvasKit).
      themeAnimationDuration: Duration.zero,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: isLocked ? const AccessGateScreen() : const HomeShell(),
      ),
    );
  }
}
