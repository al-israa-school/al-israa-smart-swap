import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Semantic color palette extension enabling O(1) Light/Dark theme lookup
/// across all screens while maintaining high contrast and brand identity.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.pageBg,
    required this.cardBg,
    required this.cardBgAlt,
    required this.cardBorder,
    required this.subtleBorder,
    required this.divider,
    required this.titleText,
    required this.strongText,
    required this.bodyText,
    required this.mutedText,
    required this.tealSoftBg,
    required this.tealPillBg,
    required this.tealBorder,
    required this.tealText,
    required this.skySoftBg,
    required this.skyPillBg,
    required this.skyBorder,
    required this.skyText,
    required this.emeraldSoftBg,
    required this.emeraldPillBg,
    required this.emeraldBorder,
    required this.emeraldText,
    required this.amberSoftBg,
    required this.amberBorder,
    required this.amberText,
    required this.roseSoftBg,
    required this.roseBorder,
    required this.roseText,
    required this.goldSoftBg,
    required this.goldText,
    required this.chipInactiveBg,
    required this.barTrackBg,
    required this.navBarBg,
    required this.headerGradient,
    required this.heroGradient,
  });

  final bool isDark;
  final Color pageBg;
  final Color cardBg;
  final Color cardBgAlt;
  final Color cardBorder;
  final Color subtleBorder;
  final Color divider;
  final Color titleText;
  final Color strongText;
  final Color bodyText;
  final Color mutedText;

  final Color tealSoftBg;
  final Color tealPillBg;
  final Color tealBorder;
  final Color tealText;

  final Color skySoftBg;
  final Color skyPillBg;
  final Color skyBorder;
  final Color skyText;

  final Color emeraldSoftBg;
  final Color emeraldPillBg;
  final Color emeraldBorder;
  final Color emeraldText;

  final Color amberSoftBg;
  final Color amberBorder;
  final Color amberText;

  final Color roseSoftBg;
  final Color roseBorder;
  final Color roseText;

  final Color goldSoftBg;
  final Color goldText;

  final Color chipInactiveBg;
  final Color barTrackBg;
  final Color navBarBg;
  final LinearGradient headerGradient;
  final LinearGradient heroGradient;

  static const AppPalette light = AppPalette(
    isDark: false,
    pageBg: AppColors.pageBackground,
    cardBg: AppColors.surface,
    cardBgAlt: AppColors.slate50,
    cardBorder: AppColors.cardBorder,
    subtleBorder: AppColors.slate200,
    divider: AppColors.slate100,
    titleText: AppColors.teal900,
    strongText: AppColors.slate900,
    bodyText: AppColors.slate700,
    mutedText: AppColors.slate500,
    tealSoftBg: AppColors.teal50,
    tealPillBg: AppColors.teal100,
    tealBorder: AppColors.teal200,
    tealText: AppColors.teal800,
    skySoftBg: AppColors.sky50,
    skyPillBg: AppColors.sky100,
    skyBorder: AppColors.sky300,
    skyText: AppColors.sky800,
    emeraldSoftBg: AppColors.emerald50,
    emeraldPillBg: AppColors.emerald100,
    emeraldBorder: AppColors.emerald300,
    emeraldText: AppColors.emerald800,
    amberSoftBg: AppColors.amber100,
    amberBorder: AppColors.amber300,
    amberText: AppColors.amber800,
    roseSoftBg: AppColors.rose50,
    roseBorder: AppColors.rose200,
    roseText: AppColors.rose700,
    goldSoftBg: AppColors.gold100,
    goldText: AppColors.gold600,
    chipInactiveBg: Colors.white,
    barTrackBg: AppColors.slate100,
    navBarBg: Colors.white,
    headerGradient: AppColors.heroGradient,
    heroGradient: LinearGradient(
      begin: Alignment.centerRight,
      end: Alignment.centerLeft,
      colors: <Color>[AppColors.teal50, Colors.white, Color(0x80FBF3DC)],
    ),
  );

  static const AppPalette dark = AppPalette(
    isDark: true,
    pageBg: Color(0xFF091416),
    cardBg: Color(0xFF112124),
    cardBgAlt: Color(0xFF172B2F),
    cardBorder: Color(0xFF213D42),
    subtleBorder: Color(0xFF254248),
    divider: Color(0xFF1E353A),
    titleText: Color(0xFFE6F6F7),
    strongText: Color(0xFFF4FBFC),
    bodyText: Color(0xFFC6DADE),
    mutedText: Color(0xFF8EAAB0),
    tealSoftBg: Color(0xFF122C30),
    tealPillBg: Color(0xFF163A40),
    tealBorder: Color(0xFF21545C),
    tealText: Color(0xFF5EEAD4),
    skySoftBg: Color(0xFF0E2433),
    skyPillBg: Color(0xFF13344A),
    skyBorder: Color(0xFF225B80),
    skyText: Color(0xFF7DD3FC),
    emeraldSoftBg: Color(0xFF0D2921),
    emeraldPillBg: Color(0xFF133B2E),
    emeraldBorder: Color(0xFF1F634C),
    emeraldText: Color(0xFF6EE7B7),
    amberSoftBg: Color(0xFF33250B),
    amberBorder: Color(0xFF664B14),
    amberText: Color(0xFFFCD34D),
    roseSoftBg: Color(0xFF36131B),
    roseBorder: Color(0xFF6E2534),
    roseText: Color(0xFFFDA4AF),
    goldSoftBg: Color(0xFF2E2410),
    goldText: Color(0xFFF5D06F),
    chipInactiveBg: Color(0xFF162A2E),
    barTrackBg: Color(0xFF1C3236),
    navBarBg: Color(0xFF0E1C1F),
    headerGradient: LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: <Color>[Color(0xFF052426), Color(0xFF08393C), Color(0xFF0D5256)],
    ),
    heroGradient: LinearGradient(
      begin: Alignment.centerRight,
      end: Alignment.centerLeft,
      colors: <Color>[Color(0xFF102B2F), Color(0xFF112124), Color(0xFF251E10)],
    ),
  );

  @override
  AppPalette copyWith({bool? isDark}) {
    if (isDark == null) return this;
    return isDark ? AppPalette.dark : AppPalette.light;
  }

  @override
  AppPalette lerp(covariant ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

/// Application Material 3 themes (Light & Dark) tuned for Arabic RTL legibility
/// and smooth cross-platform rendering on iOS & Android.
abstract final class AppTheme {
  static ThemeData buildLightTheme() {
    const p = AppPalette.light;
    const colorScheme = ColorScheme.light(
      primary: AppColors.teal600,
      onPrimary: Colors.white,
      primaryContainer: AppColors.teal100,
      onPrimaryContainer: AppColors.teal900,
      secondary: AppColors.gold500,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.gold100,
      onSecondaryContainer: AppColors.gold600,
      tertiary: AppColors.sky600,
      surface: AppColors.surface,
      onSurface: AppColors.inkPrimary,
      error: AppColors.rose700,
      outline: AppColors.cardBorder,
    );

    final baseText = Typography.material2021().black.apply(
      fontFamily: 'Cairo',
      bodyColor: AppColors.inkPrimary,
      displayColor: AppColors.teal900,
    );

    return _composeTheme(
      brightness: Brightness.light,
      colorScheme: colorScheme,
      palette: p,
      baseText: baseText,
      inputFill: Colors.white,
      inputBorder: AppColors.slate300,
      navIndicator: AppColors.teal100,
      navSelectedFg: AppColors.teal800,
      navUnselectedFg: AppColors.slate600,
      snackBg: AppColors.teal900,
      snackFg: Colors.white,
    );
  }

  static ThemeData buildDarkTheme() {
    const p = AppPalette.dark;
    const colorScheme = ColorScheme.dark(
      primary: Color(0xFF2DD4BF),
      onPrimary: Color(0xFF052426),
      primaryContainer: Color(0xFF163A40),
      onPrimaryContainer: Color(0xFFCCFBF1),
      secondary: AppColors.gold400,
      onSecondary: Color(0xFF241B06),
      secondaryContainer: Color(0xFF2E2410),
      onSecondaryContainer: Color(0xFFF5D06F),
      tertiary: Color(0xFF38BDF8),
      surface: Color(0xFF112124),
      onSurface: Color(0xFFE6F6F7),
      error: Color(0xFFFDA4AF),
      outline: Color(0xFF213D42),
    );

    final baseText = Typography.material2021().white.apply(
      fontFamily: 'Cairo',
      bodyColor: const Color(0xFFE6F6F7),
      displayColor: const Color(0xFFF4FBFC),
    );

    return _composeTheme(
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      palette: p,
      baseText: baseText,
      inputFill: const Color(0xFF162A2E),
      inputBorder: const Color(0xFF2A4A50),
      navIndicator: const Color(0xFF163A40),
      navSelectedFg: const Color(0xFF5EEAD4),
      navUnselectedFg: const Color(0xFF8EAAB0),
      snackBg: const Color(0xFF1A3A40),
      snackFg: const Color(0xFFF4FBFC),
    );
  }

  static ThemeData _composeTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required AppPalette palette,
    required TextTheme baseText,
    required Color inputFill,
    required Color inputBorder,
    required Color navIndicator,
    required Color navSelectedFg,
    required Color navUnselectedFg,
    required Color snackBg,
    required Color snackFg,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Cairo',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.pageBg,
      extensions: <ThemeExtension<dynamic>>[palette],
      textTheme: baseText.copyWith(
        headlineSmall: baseText.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: palette.titleText,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: palette.titleText,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: palette.titleText,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          height: 1.45,
          color: palette.bodyText,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.tealDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: palette.cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        hintStyle: TextStyle(color: palette.mutedText, fontSize: 12.5),
        labelStyle: TextStyle(color: palette.mutedText, fontSize: 12.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.navBarBg,
        elevation: 8,
        indicatorColor: navIndicator,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? navSelectedFg : navUnselectedFg,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? navSelectedFg : navUnselectedFg,
            size: 22,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBg,
        contentTextStyle: TextStyle(
          fontFamily: 'Cairo',
          color: snackFg,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
