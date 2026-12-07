import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgDark = Color(0xFF0D0F14);
  static const Color surfaceDark = Color(0xFF161A24);
  static const Color surfaceElevated = Color(0xFF1F2533);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonAmber = Color(0xFFFFB020);
  static const Color neonPink = Color(0xFFFF3D81);
  static const Color textPrimary = Color(0xFFF3F6FA);
  static const Color textSecondary = Color(0xFF9AA5B8);

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.dark(
      primary: neonCyan,
      secondary: neonAmber,
      tertiary: neonPink,
      surface: surfaceDark,
      onPrimary: const Color(0xFF051318),
      onSecondary: const Color(0xFF1A1000),
      onSurface: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: bgDark,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        hintStyle: const TextStyle(color: textSecondary),
        prefixIconColor: neonCyan,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: neonCyan, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceElevated,
        selectedColor: neonCyan.withValues(alpha: 0.18),
        disabledColor: surfaceDark,
        labelStyle: const TextStyle(color: textPrimary, fontSize: 13),
        secondaryLabelStyle: const TextStyle(
          color: neonCyan,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceDark,
        indicatorColor: neonCyan.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? neonCyan : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? neonCyan : textSecondary,
          );
        }),
      ),
    );
  }
}