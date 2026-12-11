import 'package:flutter/material.dart';

class VitraTheme {
  static const Color bgDark = Color(0xFF06080E);
  static const Color bgElevated = Color(0xFF0E121D);
  static const Color surfaceGlass = Color(0xFF131826);
  static const Color surfaceCard = Color(0xFF161C2C);
  static const Color borderGlass = Color(0x1FFFFFFF);
  static const Color borderSubtle = Color(0x14FFFFFF);
  static const Color accentBlue = Color(0xFF8AB4F8);
  static const Color accentBlueStrong = Color(0xFF6B9CF6);
  static const Color textPrimary = Color(0xFFF4F7FF);
  static const Color textSecondary = Color(0xFF94A0B8);
  static const Color textMuted = Color(0xFF647087);
  static const Color successGreen = Color(0xFF5CE1A6);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentBlueStrong,
        surface: surfaceGlass,
        onPrimary: Color(0xFF080C16),
        onSurface: textPrimary,
      ),
      fontFamily: 'SF Pro Display',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? const Color(0xFF090D16)
              : textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? accentBlue
              : const Color(0xFF232B3D);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}