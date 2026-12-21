import 'package:material_ui/material_ui.dart';

/// Apni Duniya theme — HOBY DESIGN (restyle 2026-12-09, v1.6.0).
///
/// DESIGN OVERRIDE (user order, 2026-12-09): the app now looks like
/// Hoby, replacing the earlier client (Ali) pastel demo palette. The
/// user explicitly ordered Hoby's design language. Apni Duniya's
/// branding, logo and name are unchanged — only colours, gradients,
/// cards, buttons and headers follow Hoby.
///
/// Hoby palette — extracted from Hoby 8.4.6 decoded
/// res/values/colors.xml + gradient drawables:
///   colorAccent #FF2D55 · primary gradient #FF5C6D -> #FE2532 ·
///   violet #6750A4 / #9A82DB / #A585FF -> #FEA2D9 / #BF94FF -> #7F8DF5
///   / #DE9BFF -> #A099FE · deep purple #472AB5 -> #352765 ·
///   gold #FFCC00 / #FFDE2F -> #E6A600 / #CD9B1C -> #F2D078 ·
///   blue #00DBFF -> #2F74FB / #7BE0FF -> #FF5398FF ·
///   main bg white #FFFFFF · text #333333 · secondary #999999 ·
///   dividers #E3E5E6 · light bg #F5F5F5 / #F6F7F8 · green #06997C.
/// Headings/body text are dark #333 on white — never white text on
/// light, never dark full-screen backgrounds. Cards are white with
/// thin light-grey borders; primary buttons are the red-pink gradient
/// with white text; gold is for VIP/rewards.
class AppColors {
  // Hoby brand colours.
  static const primary = Color(0xFFFF2D55);
  static const primaryDark = Color(0xFFFE2532);
  static const primaryLight = Color(0xFFFF5C6D);
  static const deepPurple = Color(0xFF472AB5);
  static const purple = Color(0xFF6750A4);
  static const violet = Color(0xFF9A82DB);
  static const lightViolet = Color(0xFFEADDFF);
  static const pink = Color(0xFFFF2D55);
  static const hotPink = Color(0xFFFF5C6D);
  static const royalBlue = Color(0xFF2F74FB);
  static const skyBlue = Color(0xFF7BE0FF);
  static const gold = Color(0xFFFFCC00);
  static const goldLight = Color(0xFFFFD97A);
  static const goldDark = Color(0xFFCD9B1C);
  static const goldText = Color(0xFF3D2C11);
  static const bgSoft = Color(0xFFF6F7F8);
  static const cardWhite = Colors.white;
  static const textDark = Color(0xFF333333);
  static const textMuted = Color(0xFF999999);
  static const divider = Color(0xFFE3E5E6);
  static const danger = Color(0xFFFE2532);
  static const success = Color(0xFF06997C);

  // v2.0.0 — client golden design system (LEFT reference pages):
  // white cards with THICK metallic-gold borders, glossy gold pills,
  // black bold text. Border colour sampled from the references.
  static const goldBorder = Color(0xFFE3A008);
  static const goldBorderLight = Color(0xFFF6D58A);
  static const goldDeep = Color(0xFFB8860B);
  static const creamBg = Color(0xFFFFF9EC);

  /// Thick golden card border (v2.0.0 client design).
  static Border goldCardBorder({double width = 2}) =>
      Border.all(color: goldBorder, width: width);

  /// Glossy golden pill gradient (buttons/chips in references).
  static const goldPillGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFE082), Color(0xFFFFC400), Color(0xFFE6A600)],
  );

  // Kept names (used across screens) — values are now Hoby tints.
  static const pearl = Color(0xFFFFFFFF);
  static const lightPink = Color(0xFFFFE3E8);
  static const lavender = Color(0xFFEADDFF);
  static const cream = Color(0xFFFFF8E1);
  static const powderBlue = Color(0xFFE3F2FF);
  static const champagne = Color(0xFFFFCC00);
  static const creamGold = Color(0xFFF2D078);
  static const lightGold = Color(0xFFFFDE2F);
  static const blushPink = Color(0xFFFFE3E8);

  /// Main page gradient — near-white (Hoby mainBgColor is white).
  static const purpleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFF6F7F8)],
  );

  /// Hoby signature red-pink gradient — primary buttons, chips,
  /// headers. White text/icons on this gradient stay readable.
  static const pinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5C6D), Color(0xFFFE2532)],
  );

  /// Alias of pinkGradient — the Hoby primary gradient.
  static const primaryGradient = pinkGradient;

  /// Hoby violet gradient — accents, chips, icon discs.
  /// White text/icons on this gradient stay readable.
  static const violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFBF94FF), Color(0xFF7F8DF5)],
  );

  /// Medium Hoby blue gradient for buttons, chips and icon discs.
  /// White text/icons on this gradient stay readable.
  static const blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7BE0FF), Color(0xFF5398FF)],
  );

  /// Hoby gold gradient (buttons, chips, frames). Dark brown text on it.
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFDE2F), Color(0xFFE6A600)],
  );

  /// Soft header gradient — white into a light pink tint.
  /// Dark text on it stays readable.
  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFFFE3E8)],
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
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.gold,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1E1E1E),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
