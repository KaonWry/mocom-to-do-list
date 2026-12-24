import 'package:flutter/material.dart';

/// ChronoQuest — Pastel Diorama Design Tokens
/// Matches the Stitch "ChronoQuest" reference screens (Arena, Hub, Sage).
class AppColors {
  AppColors._();

  // Palette (exact values from the reference Tailwind config)
  static const Color skyBlue = Color(0xFFC8D9E6);
  static const Color warmCream = Color(0xFFF5F2EB);
  static const Color questBoard = Color(0xFFF7F5F0);
  static const Color dividerCream = Color(0xFFEFECE6);
  static const Color periwinkle = Color(0xFF7B88C9);
  static const Color sageTeal = Color(0xFF7BB3A3);
  static const Color sageMint = Color(0xFFC5E8D5);
  static const Color mossGreen = Color(0xFFB7BD7E);
  static const Color lakeBlue = Color(0xFF8FA8D6);
  static const Color coinGold = Color(0xFFF2B84B);
  static const Color multiplierGold = Color(0xFFF6D365);
  static const Color coralHeart = Color(0xFFF27979);
  static const Color heroLp = Color(0xFF76C893);
  static const Color mysticPurple = Color(0xFF9F85E8);
  static const Color skyTint = Color(0xFFD4EEFC);
  static const Color butterYellow = Color(0xFFFCE99F);
  static const Color hardTint = Color(0xFFFAD2CF);
  static const Color slateText = Color(0xFF4A5568);
  static const Color mutedGray = Color(0xFF8A99AD);

  static const Color primary = Color(0xFF4B5895);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFDDE1FF);
  static const Color onPrimaryContainer = Color(0xFF1D2B67);
  static const Color secondary = Color(0xFF30685A);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFB2EBDA);
  static const Color onSecondaryContainer = Color(0xFF145043);
  static const Color tertiary = Color(0xFF7A5500);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFFFDEAA);
  static const Color onTertiaryContainer = Color(0xFF422C00);
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color background = warmCream;
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = questBoard;
  static const Color surfaceContainer = dividerCream;
  static const Color surfaceContainerHigh = Color(0xFFE5E2DB);
  static const Color onSurface = slateText;
  static const Color onSurfaceVariant = Color(0xFF5D6B7D);
  static const Color outline = mutedGray;
  static const Color outlineVariant = Color(0xFFC6C5D1);

  // Soft elevation shadows used by the reference
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x0F4A5568), blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(color: Color(0x144A5568), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const List<BoxShadow> floatShadow = [
    BoxShadow(color: Color(0x1F4A5568), blurRadius: 28, offset: Offset(0, 10)),
  ];
  static const List<BoxShadow> primaryShadow = [
    BoxShadow(color: Color(0x474B5895), blurRadius: 18, offset: Offset(0, 6)),
  ];

  // Backward-compatible aliases
  static const Color ground = warmCream;
  static const Color surfaceElev = surfaceContainer;
  static const Color surfaceHover = dividerCream;
  static const Color sage = sageMint;
  static const Color sageDim = Color(0x28C5E8D5);
  static const Color peach = periwinkle;
  static const Color peachDim = Color(0x287B88C9);
  static const Color yellowPastel = butterYellow;
  static const Color lavenderSoft = primaryContainer;
  static const Color mint = sageTeal;
  static const Color coral = coralHeart;
  static const Color ink = slateText;
  static const Color inkDark = primary;
  static const Color muted = mutedGray;
  static const Color line = outlineVariant;
  static const Color accent = periwinkle;
  static const Color danger = error;
  static const Color dangerDim = errorContainer;
  static const Color success = secondary;
  static const Color gold = coinGold;
  static const Color goldDim = Color(0x25F2B84B);
  static const Color arrow = Color(0xFF5A6E8C);
  static const Color bossSlime = sageTeal;
  static const Color bossGolem = coinGold;
  static const Color bossKnight = periwinkle;
  static const Color bossDragon = coralHeart;
  static const Color bossShadow = mysticPurple;
}

class AppRadius {
  AppRadius._();
  static const double sm = 8.0;
  static const double base = 12.0;
  static const double md = 18.0;
  static const double lg = 24.0;
  static const double xl = 28.0;
  static const double pill = 999.0;

  static const double card = md;
  static const double inner = md;
  static const double small = base;
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

class AppDurations {
  AppDurations._();
  static const Duration press = Duration(milliseconds: 130);
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration surfaceEnter = Duration(milliseconds: 280);
  static const Duration surfaceExit = Duration(milliseconds: 180);
  static const Duration normal = surfaceEnter;
  static const Duration slow = Duration(milliseconds: 450);
}

class AppCurves {
  AppCurves._();
  static const Curve easeOut = Cubic(0.23, 1, 0.32, 1);
  static const Curve easeInOut = Cubic(0.77, 0, 0.175, 1);
  static const Curve drawer = Cubic(0.32, 0.72, 0, 1);
  static const Curve surfaceEnter = Cubic(0.2, 0, 0, 1);
  static const Curve surfaceExit = Cubic(0.3, 0, 1, 1);
}

TextStyle _nunito(
  double size,
  double height,
  FontWeight weight, {
  double letterSpacing = 0,
  Color color = AppColors.onSurface,
}) {
  return TextStyle(
    fontFamily: 'Nunito',
    fontSize: size,
    height: height / size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    color: color,
  );
}

class AppTextStyles {
  AppTextStyles._();

  static final TextStyle displayLg = _nunito(
    36,
    44,
    FontWeight.w800,
    letterSpacing: -0.5,
  );
  static final TextStyle displayLgMobile = _nunito(
    28,
    34,
    FontWeight.w800,
    letterSpacing: -0.25,
  );
  static final TextStyle headlineLg = _nunito(
    22,
    28,
    FontWeight.w800,
    letterSpacing: -0.2,
  );
  static final TextStyle headlineMd = _nunito(18, 24, FontWeight.w700);
  static final TextStyle titleMd = _nunito(16, 22, FontWeight.w700);
  static final TextStyle bodyMd = _nunito(14, 20, FontWeight.w600);
  static final TextStyle labelLg = _nunito(
    14,
    18,
    FontWeight.w700,
    letterSpacing: 0.1,
  );
  static final TextStyle labelSm = _nunito(
    12,
    16,
    FontWeight.w700,
    letterSpacing: 0.1,
  );
  static final TextStyle labelXs = _nunito(
    11,
    14,
    FontWeight.w700,
    letterSpacing: 0.2,
  );
  static final TextStyle monoSm = TextStyle(
    fontFamily: 'Spline Sans Mono',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  // Backward-compatible aliases
  static final TextStyle display = displayLgMobile;
  static final TextStyle heading = headlineMd;
  static final TextStyle title = titleMd;
  static final TextStyle body = bodyMd.copyWith(color: AppColors.onSurfaceVariant);
  static final TextStyle bodyBold = bodyMd.copyWith(fontWeight: FontWeight.w700);
  static final TextStyle label = labelXs;
  static final TextStyle caption = labelSm.copyWith(
    color: AppColors.onSurfaceVariant,
  );
  static final TextStyle statNumber = displayLgMobile;
}

const List<FontFeature> kTabularFigures = [FontFeature.tabularFigures()];

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Nunito',
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.warmCream,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,
      tertiary: AppColors.tertiary,
      onTertiary: AppColors.onTertiary,
      tertiaryContainer: AppColors.tertiaryContainer,
      onTertiaryContainer: AppColors.onTertiaryContainer,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.onErrorContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'Nunito',
      bodyColor: AppColors.onSurface,
      displayColor: AppColors.onSurface,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: AppTextStyles.headlineMd,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      titleTextStyle: AppTextStyles.headlineMd,
      contentTextStyle: AppTextStyles.bodyMd,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        disabledBackgroundColor: AppColors.dividerCream,
        disabledForegroundColor: AppColors.mutedGray,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        textStyle: AppTextStyles.labelLg,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: AppTextStyles.labelSm,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: AppTextStyles.labelSm,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceContainer,
      hintStyle: AppTextStyles.bodyMd.copyWith(
        color: AppColors.onSurfaceVariant.withValues(alpha: 0.75),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.onPrimaryContainer,
      contentTextStyle: AppTextStyles.bodyMd.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    ),
    dividerColor: AppColors.dividerCream,
    dividerTheme: const DividerThemeData(
      color: AppColors.dividerCream,
      thickness: 1,
      space: 1,
    ),
  );
}
