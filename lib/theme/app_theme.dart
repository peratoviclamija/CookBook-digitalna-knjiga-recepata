import 'package:flutter/material.dart';

class AppTheme {
  static const Color beige = Color(0xFFF7EFE5);
  static const Color cream = Color(0xFFFFFAF4);
  static const Color pink = Color(0xFFF2B8C6);
  static const Color darkPink = Color(0xFFC9788E);
  static const Color brown = Color(0xFF4A3B3B);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: pink,
      brightness: Brightness.light,
    ).copyWith(
      primary: darkPink,
      onPrimary: Colors.white,
      secondary: pink,
      onSecondary: brown,
      surface: cream,
      onSurface: brown,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: beige,
      appBarTheme: const AppBarTheme(
        backgroundColor: beige,
        foregroundColor: brown,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: brown,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: cream,
        indicatorColor: pink,
      ),
    );
  }
}