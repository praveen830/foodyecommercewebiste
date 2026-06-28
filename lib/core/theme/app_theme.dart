import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0C4B82)),
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Inter', // Assuming Inter or similar sans-serif font
    );
  }
}
