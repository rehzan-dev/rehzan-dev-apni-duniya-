import 'package:material_ui/material_ui.dart';

class AppMotion {
  static Duration duration(BuildContext context, [int ms = 175]) =>
      MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : Duration(milliseconds: ms);
}

/// Pink ribbon, sapphire and gold from the original AD poster. Keep
/// light reading surfaces separate from the saturated action colours.
class AppColors {
  static const launch = Color(0xFF290D32);
  static const primary = Color(0xFFAD005C);
  static const primaryDark = Color(0xFF80004C);
  static const primaryLight = Color(0xFFC11071);
  static const deepPurple = Color(0xFF4B165D);
  static const purple = Color(0xFF73268A);
  static const violet = Color(0xFF7741A7);
  static const lightViolet = Color(0xFFF2E6FF);
  static const pink = primary;
  static const hotPink = primaryLight;
  static const royalBlue = Color(0xFF164AAB);
  static const skyBlue = Color(0xFF77E4FF);
  static const gold = Color(0xFFFFC328);
  static const goldLight = Color(0xFFFFDF83);
  static const goldDark = Color(0xFF805000);
  static const goldText = Color(0xFF442008);
  static const bgSoft = Color(0xFFFFF7FB);
  static const cardWhite = Colors.white;
  static const textDark = Color(0xFF30172F);
  static const textMuted = Color(0xFF6E576D);
  static const divider = Color(0xFFEBDDE6);
  static const danger = Color(0xFFB91E37);
  static const success = Color(0xFF006C54);
  static const goldBorder = Color(0xFFE7AD48);
  static const goldBorderLight = Color(0xFFF6D7A0);
  static const goldDeep = Color(0xFF925904);
  static const creamBg = Color(0xFFFFF9F5);

  static Border goldCardBorder({double width = 1.25}) =>
      Border.all(color: goldBorder, width: width);

  static const goldPillGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFE69E), Color(0xFFFFCD45), Color(0xFFFFB32F)],
  );

  static const pearl = Color(0xFFFFFBFC);
  static const lightPink = Color(0xFFFFE4F0);
  static const lavender = lightViolet;
  static const cream = Color(0xFFFFF8E1);
  static const powderBlue = Color(0xFFE3F2FF);
  static const champagne = gold;
  static const creamGold = Color(0xFFF2D078);
  static const lightGold = Color(0xFFFFDE2F);
  static const blushPink = lightPink;

  static const welcomeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [launch, Color(0xFF690C51), launch],
  );
  static const purpleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.white, bgSoft],
  );
  static const pinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primaryDark],
  );
  static const primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [deepPurple, primary],
  );
  static const violetGradient = LinearGradient(
    colors: [purple, Color(0xFF543794)],
  );
  static const blueGradient = LinearGradient(
    colors: [Color(0xFF1063AE), Color(0xFF30308B)],
  );
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, Color(0xFFFFBA27)],
  );
  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE9F3), pearl, Color(0xFFFFF2D9)],
  );

  /// Room Rewards chest colours — one colour per level, as in the
  /// client's KolaParty screenshots (2026-12-08): Lv1 green, Lv2 blue,
  /// Lv3 pink, Lv4 purple, Lv5 red/gold.
  static const chestGreenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF147448), Color(0xFF126741), Color(0xFF17562D)],
  );
  static const chestPurpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8C328F), Color(0xFF703C9B), Color(0xFF6A1B9A)],
  );
  static const chestRedGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFAF4C00), Color(0xFFBC2637), Color(0xFFA61E29)],
  );
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.royalBlue,
        onSecondary: Colors.white,
        tertiary: AppColors.goldDark,
        onTertiary: Colors.white,
        error: AppColors.danger,
        onSurface: AppColors.textDark,
        onSurfaceVariant: AppColors.textMuted,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.pearl,
      dividerColor: AppColors.divider,
      hoverColor: const Color(0x0FAD005C),
      focusColor: const Color(0x24164AAB),
      highlightColor: const Color(0x12AD005C),
      splashColor: const Color(0x1CAD005C),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textDark,
        displayColor: AppColors.textDark,
        fontFamily: 'Barlow',
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          alignment: Alignment.center,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(alignment: Alignment.center),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(alignment: Alignment.center),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(alignment: Alignment.center),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: AppColors.textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF341635),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
