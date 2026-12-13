import 'package:flutter/material.dart';

class VitraTheme {
  static const Color bgDark = Color(0xFF05070D);
  static const Color bgElevated = Color(0xFF0B0F1A);
  static const Color surfaceGlass = Color(0xFF111625);
  static const Color surfaceCard = Color(0xFF141B2D);
  static const Color borderGlass = Color(0x26FFFFFF);
  static const Color borderSubtle = Color(0x16FFFFFF);
  static const Color accentBlue = Color(0xFF7CB2FF);
  static const Color accentBlueStrong = Color(0xFF538DFF);
  static const Color accentViolet = Color(0xFF9B7BFF);
  static const Color textPrimary = Color(0xFFF6F8FF);
  static const Color textSecondary = Color(0xFF99A6C2);
  static const Color textMuted = Color(0xFF63708A);
  static const Color successGreen = Color(0xFF4ADE80);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentViolet,
        surface: surfaceGlass,
        onPrimary: Color(0xFF060A13),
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
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? const Color(0xFF060A13)
              : textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? accentBlue
              : const Color(0xFF222B40);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}