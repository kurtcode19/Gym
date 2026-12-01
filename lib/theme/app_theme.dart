import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Core design tokens for Jay's Fitness ("Graphite, Stone & Brushed Bronze").
class AppColors {
  AppColors._();

  // Architectural Surfaces
  static const Color canvas = Color(0xFFEEECE7); // Cool architectural stone plaster
  static const Color surface = Color(0xFFFFFFFF); // Crisp heavy cardstock
  static const Color surfaceMuted = Color(0xFFE5E2DA);

  // Graphite Ink & Dark Architectural Surfaces
  static const Color obsidian = Color(0xFF16181A); // Matte architectural graphite
  static const Color obsidianSoft = Color(0xFF202327); // Elevated graphite key/surface
  static const Color slate = Color(0xFF5D6166); // Secondary ink
  static const Color slateLight = Color(0xFF8E9298); // Tertiary ink

  // Hairlines
  static const Color border = Color(0xFFDDD9D0);
  static const Color borderSubtle = Color(0xFFE6E3DB);
  static const Color borderDark = Color(0xFF2B2F35);

  // Signature Brushed Bronze Accent
  static const Color accent = Color(0xFF8C6D46); // Brushed bronze (high contrast on light)
  static const Color accentBright = Color(0xFFD4B483); // Champagne bronze (for dark graphite)
  static const Color accentSoft = Color(0xFFF4EFE6); // Subtle bronze wash

  // Refined Club Semantic Colors
  static const Color positive = Color(0xFF1F6A48); // Deep club evergreen
  static const Color positiveSoft = Color(0xFFE7F2EC);
  static const Color warning = Color(0xFFA85517); // Burnished amber
  static const Color warningSoft = Color(0xFFFAF0E6);
  static const Color danger = Color(0xFFA62639); // Deep oxblood crimson
  static const Color dangerSoft = Color(0xFFFBECEF);
}

class AppRadius {
  AppRadius._();

  static const double sm = 6.0;
  static const double md = 10.0;
  static const double lg = 14.0;
  static const double xl = 20.0;
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0916181A),
      blurRadius: 12,
      offset: Offset(0, 3),
    ),
  ];

  static const List<BoxShadow> dock = [
    BoxShadow(
      color: Color(0x2E16181A),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> hero = [
    BoxShadow(
      color: Color(0x1C16181A),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> nav = dock;
}

class AppTheme {
  AppTheme._();

  /// Editorial architectural display face (Syne) for titles & headlines,
  /// switching to crisp tabular DM Sans when displaying numeric figures.
  static TextStyle displayStyle({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.obsidian,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) {
    if (tabular) {
      return GoogleFonts.dmSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing ?? -0.4,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
    }
    return GoogleFonts.syne(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing ?? -0.3,
    );
  }

  /// Sleek geometric body & UI control face (DM Sans).
  static TextStyle bodyStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.obsidian,
    double? height,
    bool tabular = false,
  }) {
    return GoogleFonts.dmSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.dmSansTextTheme();

    final textTheme = baseTextTheme.copyWith(
      displayLarge: displayStyle(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          height: 1.08,
          letterSpacing: -0.8),
      displayMedium: displayStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          height: 1.12,
          letterSpacing: -0.5),
      headlineMedium: displayStyle(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          height: 1.2,
          letterSpacing: -0.3),
      headlineSmall:
          displayStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.25),
      titleLarge: displayStyle(fontSize: 17, fontWeight: FontWeight.w700),
      titleMedium: bodyStyle(fontSize: 15, fontWeight: FontWeight.w600),
      titleSmall: bodyStyle(
          fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate),
      bodyLarge:
          bodyStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.45),
      bodyMedium:
          bodyStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.45),
      bodySmall: bodyStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.slate,
          height: 1.4),
      labelLarge: bodyStyle(fontSize: 14, fontWeight: FontWeight.w600),
      labelMedium: bodyStyle(
          fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate),
      labelSmall: bodyStyle(
          fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.slate),
    );

    const colorScheme = ColorScheme.light(
      primary: AppColors.accent,
      onPrimary: Colors.white,
      primaryContainer: AppColors.accentSoft,
      onPrimaryContainer: AppColors.accent,
      secondary: AppColors.obsidian,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.obsidian,
      error: AppColors.danger,
      onError: Colors.white,
      outline: AppColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      primaryColor: AppColors.accent,
      scaffoldBackgroundColor: AppColors.canvas,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.obsidian,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        iconTheme: const IconThemeData(color: AppColors.obsidian, size: 22),
        titleTextStyle: displayStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.obsidian,
          letterSpacing: -0.4,
        ),
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.obsidian,
        foregroundColor: AppColors.accentBright,
        elevation: 3,
        highlightElevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        extendedTextStyle: bodyStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.obsidian,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.surfaceMuted,
          disabledForegroundColor: AppColors.slateLight,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: bodyStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.obsidian,
          side: const BorderSide(color: AppColors.border, width: 1),
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: bodyStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.obsidian,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: bodyStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.accent,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: bodyStyle(fontSize: 14, color: AppColors.slate),
        hintStyle: bodyStyle(fontSize: 14, color: AppColors.slateLight),
        prefixIconColor: AppColors.slate,
        suffixIconColor: AppColors.slate,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.obsidian,
        contentTextStyle: bodyStyle(fontSize: 14, color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        titleTextStyle: displayStyle(fontSize: 18, fontWeight: FontWeight.w700),
        contentTextStyle: bodyStyle(fontSize: 14, color: AppColors.slate),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.obsidian,
        unselectedLabelColor: AppColors.slate,
        labelStyle: bodyStyle(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            bodyStyle(fontSize: 14, fontWeight: FontWeight.w500),
        indicatorColor: AppColors.accent,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: AppColors.border,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.obsidian,
        labelStyle: bodyStyle(fontSize: 13, fontWeight: FontWeight.w500),
        secondaryLabelStyle: bodyStyle(
            fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}
