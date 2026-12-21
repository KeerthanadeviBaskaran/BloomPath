import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color emerald = Color(0xFF0F4C3A);
  static const Color teal = Color(0xFF14B8A6);
  static const Color cream = Color(0xFFF8FAF9);
  static const Color slate = Color(0xFF0F172A);
  static const Color slateSurface = Color(0xFF1E293B);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: emerald,
      brightness: Brightness.light,
      primary: emerald,
      secondary: teal,
      surface: cream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: cream,
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: emerald,
      brightness: Brightness.dark,
      primary: teal,
      secondary: emerald,
      surface: slate,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: slate,
    );
  }
}
