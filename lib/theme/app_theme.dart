import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8F7FC),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF8064C8),
        brightness: Brightness.light,
      ),
    );
  }
}
