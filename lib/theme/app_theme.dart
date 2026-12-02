import 'package:flutter/material.dart';

/// Quest Rush — EduWave Dark Neo-Grotesque Design Tokens
/// Based on the minimalist matte black + sage mint + warm peach reference.

class AppColors {
  AppColors._();

  // Backgrounds & Surfaces
  static const Color ground       = Color(0xFF0C0D11); // Deep matte black canvas
  static const Color surface      = Color(0xFF16171D); // Primary dark card
  static const Color surfaceElev  = Color(0xFF1E2028); // Elevated sub-card
  static const Color surfaceHover = Color(0xFF262833); // Chip & input background

  // Core Accent Palette (Exact EduWave references)
  static const Color sage         = Color(0xFF9DE3AF); // Sage Mint (Hero Card fill)
  static const Color sageDim      = Color(0x289DE3AF); // Sage tint
  static const Color peach        = Color(0xFFFFA885); // Warm Peach / Tangerine (Active badges)
  static const Color peachDim     = Color(0x28FFA885); // Peach tint
  static const Color yellowPastel = Color(0xFFFFD166); // Warm butter yellow
  static const Color lavenderSoft = Color(0xFFA5B4FC); // Soft lavender

  // Backward-compatible aliases
  static const Color mint         = sage;
  static const Color coral        = peach;

  // Typography
  static const Color ink          = Color(0xFFFFFFFF); // High-contrast crisp white
  static const Color inkDark      = Color(0xFF0C0D11); // Deep dark text (on Sage/Peach cards)
  static const Color muted        = Color(0xFF858899); // Slate muted text
  static const Color line         = Color(0xFF22242E); // Subtle border line

  // Functional Semantic
  static const Color accent       = Color(0xFFFFA885); // Primary accent (Peach)
  static const Color danger       = Color(0xFFFF5C5C); // Crisp Coral Red
  static const Color dangerDim    = Color(0x28FF5C5C);
  static const Color success      = Color(0xFF9DE3AF); // Sage Green
  static const Color gold         = Color(0xFFFFC043); // Amber Gold coin
  static const Color goldDim      = Color(0x25FFC043);

  // Boss Colors (Vibrant tones calibrated for EduWave dark mode)
  static const Color bossSlime    = Color(0xFF9DE3AF); // Sage Mint
  static const Color bossGolem    = Color(0xFFFFA885); // Peach
  static const Color bossKnight   = Color(0xFFA5B4FC); // Lavender
  static const Color bossDragon   = Color(0xFFFF6B6B); // Coral Flame
  static const Color bossShadow   = Color(0xFFD8B4FE); // Lilac
}

class AppRadius {
  AppRadius._();
  static const double card   = 28.0; // Large friendly rounded card
  static const double inner  = 18.0; // Input & sub-container radius
  static const double small  = 12.0; // Micro tags
  static const double pill   = 100.0; // Buttons, dock & category pills
}

class AppSpacing {
  AppSpacing._();
  static const double xs  = 4.0;
  static const double sm  = 8.0;
  static const double md  = 12.0;
  static const double lg  = 16.0;
  static const double xl  = 20.0;
  static const double xxl = 24.0;
}

class AppDurations {
  AppDurations._();
  static const Duration micro  = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow   = Duration(milliseconds: 450);
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle display = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.8,
    color: AppColors.ink,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: AppColors.ink,
  );

  static const TextStyle title = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.45,
    color: AppColors.muted,
  );

  static const TextStyle bodyBold = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.ink,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.6,
    color: AppColors.muted,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.muted,
  );

  static const TextStyle statNumber = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.8,
    color: AppColors.ink,
  );
}

ThemeData buildAppTheme() {
  return ThemeData.dark().copyWith(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.ground,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.peach,
      secondary: AppColors.sage,
      surface: AppColors.surface,
      error: AppColors.danger,
      onPrimary: AppColors.inkDark,
      onSurface: AppColors.ink,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.line, width: 1.2),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.peach,
        foregroundColor: AppColors.inkDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.muted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
