import 'package:flutter/material.dart';

/// Paleta "crecimiento": verde bosque (constancia), arena (calma) y
/// terracota (atención sin alarma). Los pares texto/fondo se verifican en
/// test/app_theme_test.dart.
class AppTheme {
  static const _light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2F6B52),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD3EADC),
    onPrimaryContainer: Color(0xFF0F3324),
    secondary: Color(0xFF55705F),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDFE9DD),
    onSecondaryContainer: Color(0xFF17291F),
    tertiary: Color(0xFF9C4A2B),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFBE3D6),
    onTertiaryContainer: Color(0xFF4A1F0C),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFAF7F0),
    onSurface: Color(0xFF1F2A24),
    onSurfaceVariant: Color(0xFF55625A),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFDF8),
    surfaceContainer: Color(0xFFF3EFE5),
    surfaceContainerHigh: Color(0xFFEEEADF),
    surfaceContainerHighest: Color(0xFFE9E4D8),
    outline: Color(0xFF75817A),
    outlineVariant: Color(0xFFDDD8CB),
  );

  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8FD3AE),
    onPrimary: Color(0xFF05351F),
    primaryContainer: Color(0xFF1F4D39),
    onPrimaryContainer: Color(0xFFCDEEDB),
    secondary: Color(0xFFB4CCBB),
    onSecondary: Color(0xFF20352A),
    secondaryContainer: Color(0xFF364B3F),
    onSecondaryContainer: Color(0xFFD0E8D7),
    tertiary: Color(0xFFF2B08F),
    onTertiary: Color(0xFF53220B),
    tertiaryContainer: Color(0xFF6E3820),
    onTertiaryContainer: Color(0xFFFFDBCB),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    surface: Color(0xFF111713),
    onSurface: Color(0xFFE5EBE5),
    onSurfaceVariant: Color(0xFFAEBBB2),
    surfaceContainerLowest: Color(0xFF0C110E),
    surfaceContainerLow: Color(0xFF19211C),
    surfaceContainer: Color(0xFF1D2620),
    surfaceContainerHigh: Color(0xFF232D26),
    surfaceContainerHighest: Color(0xFF2A352E),
    outline: Color(0xFF89958D),
    outlineVariant: Color(0xFF34403A),
  );

  static ThemeData light() => _build(_light);
  static ThemeData dark() => _build(_dark);

  static ThemeData _build(ColorScheme c) {
    final radius = BorderRadius.circular(14);
    return ThemeData(
      colorScheme: c,
      useMaterial3: true,
      scaffoldBackgroundColor: c.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: c.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surfaceContainer,
        indicatorColor: c.primaryContainer,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: radius),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
