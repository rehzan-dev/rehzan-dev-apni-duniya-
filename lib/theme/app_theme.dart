import 'package:flutter/material.dart';

/// Apni Duniya brand theme — deep purple + gold, matched to the official logo.
class AppColors {
  static const deepPurple = Color(0xFF2A0A4A);
  static const purple = Color(0xFF4B148F);
  static const violet = Color(0xFF7B1FA2);
  static const lightViolet = Color(0xFFB388FF);
  static const gold = Color(0xFFF5C542);
  static const goldLight = Color(0xFFFFD968);
  static const goldDark = Color(0xFFC9930A);
  static const bgSoft = Color(0xFFF7F2FF);
  static const cardWhite = Colors.white;
  static const textDark = Color(0xFF241335);
  static const textMuted = Color(0xFF7A6E8F);
  static const danger = Color(0xFFE53935);
  static const success = Color(0xFF2EAF5B);

  static const purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B0F66), Color(0xFF5E17A6), Color(0xFF7B1FA2)],
  );
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD968), Color(0xFFF5C542), Color(0xFFE8A90C)],
  );
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.purple,
        primary: AppColors.purple,
        secondary: AppColors.gold,
        surface: AppColors.bgSoft,
      ),
      scaffoldBackgroundColor: AppColors.bgSoft,
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textDark,
        displayColor: AppColors.textDark,
        fontFamily: 'Roboto',
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.deepPurple,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
