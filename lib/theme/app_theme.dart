import 'package:flutter/material.dart';

/// Apni Duniya brand theme — vibrant hot pink / royal blue / purple + gold,
/// matched to the client's official design sheets and app icon (2026-12-04).
class AppColors {
  static const deepPurple = Color(0xFF2A0A4A);
  static const purple = Color(0xFF6C1BD8);
  static const violet = Color(0xFFB5179E);
  static const lightViolet = Color(0xFFFF8FC7);
  static const pink = Color(0xFFFF2E93);
  static const hotPink = Color(0xFFE0218A);
  static const royalBlue = Color(0xFF2456E6);
  static const skyBlue = Color(0xFF29B6F6);
  static const gold = Color(0xFFF5C542);
  static const goldLight = Color(0xFFFFD968);
  static const goldDark = Color(0xFFC9930A);
  static const bgSoft = Color(0xFFFDF3FA);
  static const cardWhite = Colors.white;
  static const textDark = Color(0xFF2A1030);
  static const textMuted = Color(0xFF8A7396);
  static const danger = Color(0xFFE53935);
  static const success = Color(0xFF2EAF5B);

  /// Main brand gradient (pink -> violet -> royal blue), as in the designs.
  static const purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF2E93), Color(0xFF7B1FE0), Color(0xFF2456E6)],
  );
  static const pinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5DA2), Color(0xFFFF2E93), Color(0xFFB5179E)],
  );
  static const blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF29B6F6), Color(0xFF2456E6), Color(0xFF1B2CC1)],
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
