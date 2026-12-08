import 'package:flutter/material.dart';

/// Apni Duniya brand theme — SOFT PASTEL LUXURY GLOSSY, the client's
/// original demo design (restored 2026-12-07, v1.3.0).
///
/// Exact client palette:
///   Pearl White #FBF0F6 30% · Light Pink #F7D1F0 25% · Light Lavender
///   #EDE1FA 15% · Light Cream #FFF2DF 10% · Powder Blue #DCEEFF 7% ·
///   Champagne Gold #F6D58A 7% · Rose Pink #F02D85 3% (accents only) ·
///   Royal Purple #8D55CE 2% (accents only) · Blue Accent #359DEB 1%.
/// Also Light Pink #F3DCE2, Cream #F7E6BD, Light Gold #F2D99F.
/// Headings/body text are dark plum/navy (#2A1B4A / #4A2B6B) on light
/// surfaces — never white text on light, never dark full-screen
/// backgrounds. Card borders are thin champagne gold; buttons are
/// rose/purple/gold glossy with soft 3D depth + highlight.
class AppColors {
  // Dark plum — text colour on light surfaces (NOT a background).
  static const deepPurple = Color(0xFF4A2B6B);
  static const purple = Color(0xFF8D55CE);
  static const violet = Color(0xFFB388EB);
  static const lightViolet = Color(0xFFEDE1FA);
  static const pink = Color(0xFFF02D85);
  static const hotPink = Color(0xFFE85AA0);
  static const royalBlue = Color(0xFF359DEB);
  static const skyBlue = Color(0xFF7CC4F5);
  static const gold = Color(0xFFF6D58A);
  static const goldLight = Color(0xFFFBE9B7);
  static const goldDark = Color(0xFFA87B1F);
  static const bgSoft = Color(0xFFFBF0F6);
  static const cardWhite = Colors.white;
  static const textDark = Color(0xFF2A1B4A);
  static const textMuted = Color(0xFF8A7396);
  static const danger = Color(0xFFE53935);
  static const success = Color(0xFF2EAF5B);

  // Named pastel palette (client spec).
  static const pearl = Color(0xFFFBF0F6);
  static const lightPink = Color(0xFFF7D1F0);
  static const lavender = Color(0xFFEDE1FA);
  static const cream = Color(0xFFFFF2DF);
  static const powderBlue = Color(0xFFDCEEFF);
  static const champagne = Color(0xFFF6D58A);
  static const creamGold = Color(0xFFF7E6BD);
  static const lightGold = Color(0xFFF2D99F);
  static const blushPink = Color(0xFFF3DCE2);

  /// Main page gradient — LIGHT pastel (pearl -> light pink -> lavender).
  /// Used as full-screen / header backgrounds; text on it is dark plum.
  static const purpleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFDEAF6), Color(0xFFF7D1F0), Color(0xFFEDE1FA)],
  );

  /// Glossy rose gradient for buttons, chips and icon discs.
  /// White text/icons on this gradient stay readable.
  static const pinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF062A8), Color(0xFFF02D85), Color(0xFFC0439E)],
  );

  /// Medium powder-blue gradient for buttons, chips and icon discs.
  /// White text/icons on this gradient stay readable.
  static const blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6FBDF0), Color(0xFF359DEB), Color(0xFF2B7FD4)],
  );

  /// Champagne gold gradient (buttons, chips, frames). Dark plum text on it.
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFBE9B7), Color(0xFFF6D58A), Color(0xFFE8C86A)],
  );

  /// Soft header gradient — light pink into lavender.
  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF7D1F0), Color(0xFFEDE1FA)],
  );

  /// Room Rewards chest colours — one colour per level, as in the
  /// client's KolaParty screenshots (2026-12-08): Lv1 green, Lv2 blue,
  /// Lv3 pink, Lv4 purple, Lv5 red/gold.
  static const chestGreenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9BE15D), Color(0xFF4CAF50), Color(0xFF2E7D32)],
  );
  static const chestPurpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFCE93D8), Color(0xFF8D55CE), Color(0xFF6A1B9A)],
  );
  static const chestRedGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD54F), Color(0xFFF44336), Color(0xFFC62828)],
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
        foregroundColor: AppColors.deepPurple,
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
          borderSide: BorderSide(color: AppColors.gold.withOpacity(0.6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.gold.withOpacity(0.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.purple, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        shadowColor: const Color(0xFFF02D85).withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.gold.withOpacity(0.45), width: 1),
        ),
      ),
      dialogTheme: const DialogTheme(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.deepPurple,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
