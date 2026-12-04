import 'package:flutter/material.dart';

/// Apni Duniya Royal Luxury Theme — cosmic hot-magenta -> royal purple ->
/// midnight indigo with metallic 3D gold borders, glossy cards, and sparkle accents.
class AppColors {
  // Core Royal Palette
  static const deepPurple = Color(0xFF180A3C);
  static const midnightIndigo = Color(0xFF120B3A);
  static const royalIndigo = Color(0xFF23135E);
  static const purple = Color(0xFF6C1BD8);
  static const violet = Color(0xFFB5179E);
  static const lightViolet = Color(0xFFFF8FC7);
  static const pink = Color(0xFFFF1E8E);
  static const hotPink = Color(0xFFE9108C);
  static const royalBlue = Color(0xFF2456E6);
  static const skyBlue = Color(0xFF29B6F6);

  // Metallic Gold Palette
  static const gold = Color(0xFFF5C542);
  static const goldLight = Color(0xFFFFEE9C);
  static const goldBright = Color(0xFFFFD859);
  static const goldDark = Color(0xFFB87B00);

  // Surfaces & Text (Royal Dark Luxury)
  static const bgSoft = Color(0xFF1D0E4A);
  static const cardWhite = Color(0xFF2A1663);
  static const cardGlass = Color(0xCC241256);
  static const cardDeep = Color(0xE6190C40);
  static const cardSurfaceLight = Color(0xFFF9ECFF);
  static const textDark = Color(0xFFFFFFFF);
  static const textOnGold = Color(0xFF2A0A4A);
  static const textMuted = Color(0xFFD0B8E8);
  static const danger = Color(0xFFFF4D6D);
  static const success = Color(0xFF38E07B);

  /// Main screen cosmic background gradient (magenta -> royal violet -> deep indigo).
  static const royalBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.34, 0.72, 1.0],
    colors: [
      Color(0xFFE9108C),
      Color(0xFF7D1EA6),
      Color(0xFF2B146B),
      Color(0xFF130B3D),
    ],
  );

  /// Brand header gradient (hot pink -> violet -> royal blue).
  static const purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF1E8E), Color(0xFF7B1FE0), Color(0xFF2456E6)],
  );

  static const pinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5DA2), Color(0xFFFF1E8E), Color(0xFFB5179E)],
  );

  static const blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF38C6FF), Color(0xFF2456E6), Color(0xFF1B2CC1)],
  );

  static const goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.42, 0.75, 1.0],
    colors: [
      Color(0xFFFFF3B0),
      Color(0xFFFFD452),
      Color(0xFFE6A310),
      Color(0xFFC47E00),
    ],
  );

  static const goldBorderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFF4B8),
      Color(0xFFF5C542),
      Color(0xFFB87800),
      Color(0xFFFFE17D),
    ],
  );

  static const cardGlassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xD9381D7A),
      Color(0xD9211054),
    ],
  );

  static const cardMagentaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xE6B51E8C),
      Color(0xE65C157A),
    ],
  );

  static const cardBlueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xE62E62E8),
      Color(0xE61C247A),
    ],
  );

  static const navBarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF2C1366),
      Color(0xFF140938),
    ],
  );
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: AppColors.pink,
        primary: AppColors.gold,
        secondary: AppColors.pink,
        surface: AppColors.deepPurple,
      ),
      scaffoldBackgroundColor: AppColors.deepPurple,
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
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
          foregroundColor: AppColors.textOnGold,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xB3190C42),
        hintStyle: const TextStyle(color: Color(0xFFB59CD1)),
        prefixIconColor: AppColors.goldBright,
        suffixIconColor: AppColors.goldBright,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: AppColors.gold.withOpacity(0.75), width: 1.3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.goldLight, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: CardTheme(
        color: AppColors.cardGlass,
        elevation: 6,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.gold.withOpacity(0.7), width: 1.3),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: const Color(0xFF241154),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.gold, width: 1.6),
        ),
        titleTextStyle: const TextStyle(color: AppColors.goldLight, fontSize: 19, fontWeight: FontWeight.w800),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFF231052),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF2E146B),
        contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.gold, width: 1.2),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dividerColor: AppColors.gold.withOpacity(0.22),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.goldLight : Colors.white70),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.pink : Colors.white24),
      ),
    );
  }
}
