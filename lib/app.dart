
import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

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
