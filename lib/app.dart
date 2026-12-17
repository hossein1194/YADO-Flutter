import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

class YadoApp extends StatelessWidget {
  const YadoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YADO',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
