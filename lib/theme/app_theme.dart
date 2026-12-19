import 'package:material_ui/material_ui.dart';

class AppTheme {
  static ThemeData get lightTheme {
    const brand = Color(0xFF8064C8);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8F7FC),
      colorScheme: ColorScheme.fromSeed(
        seedColor: brand,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: Color(0xFFF8F7FC),
      ),
    );
  }
}
