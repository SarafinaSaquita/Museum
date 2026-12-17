import 'package:flutter/material.dart';

/// Palet warna aplikasi (tema galeri museum: gelap dengan aksen emas).
class AppColors {
  static const Color background = Color(0xFF1A1613);
  static const Color header = Color(0xFF241E1A);
  static const Color surface = Color(0xFF2A2522);
  static const Color gold = Color(0xFFE0B25C);
  static const Color textMuted = Color(0xB3FFFFFF); // putih 70%
  static const Color textFaint = Color(0x61FFFFFF); // putih 38%
  static const Color overlay = Color(0xE6000000); // hitam 90%
}

/// Tema global aplikasi (Material 3, mode gelap, font bawaan Roboto).
class AppTheme {
  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.header,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.textFaint,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
