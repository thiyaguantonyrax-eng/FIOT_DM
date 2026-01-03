import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Fx {
  // Brand & semantic
  static const primary = Color(0xFF3E97FF); // --bs-primary
  static const success = Color(0xFF50CD89); // --bs-success
  static const info    = Color(0xFF7239EA); // --bs-info
  static const warning = Color(0xFFFFC700); // --bs-warning
  static const danger  = Color(0xFFF1416C); // --bs-danger

  // Grays (Light theme)  :contentReference[oaicite:2]{index=2}
  static const gray100 = Color(0xFFF9F9F9);
  static const gray200 = Color(0xFFF1F1F4);
  static const gray300 = Color(0xFFDBDFE9);
  static const gray400 = Color(0xFFC4CADA);
  static const gray500 = Color(0xFF99A1B7);
  static const gray600 = Color(0xFF78829D);
  static const gray700 = Color(0xFF4B5675);
  static const gray800 = Color(0xFF252F4A);
  static const gray900 = Color(0xFF071437);

  // Light base  :contentReference[oaicite:3]{index=3}
  static const bodyBgLight  = Color(0xFFFFFFFF);
  static const bodyTextLight= gray900;
  static const borderLight  = gray200;
  static const radius       = 0.65; // rem ≈ 10px; we’ll use 12

  // Dark base (subset)  :contentReference[oaicite:4]{index=4}
  static const bodyBgDark   = Color(0xFF15171C);
  static const bodyTextDark = Color(0xFFF5F5F5);
  static const borderDark   = Color(0xFF26272F);
}

ThemeData metronicLight() {
  final textTheme = GoogleFonts.interTextTheme().copyWith(
    bodyMedium: GoogleFonts.inter(
      fontSize: 16, height: 1.5, color: Fx.bodyTextLight,
    ),
  );

  final colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Fx.primary,
    onPrimary: Colors.white,
    secondary: Fx.gray200,
    onSecondary: Fx.gray900,
    surface: Fx.bodyBgLight,
    onSurface: Fx.bodyTextLight,
    error: Fx.danger,
    onError: Colors.white,
    tertiary: Fx.success,
    onTertiary: Colors.white,
    surfaceContainerHighest: Fx.gray100,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: Fx.bodyBgLight,
    textTheme: textTheme.apply(bodyColor: Fx.bodyTextLight, displayColor: Fx.bodyTextLight),
    dividerTheme: const DividerThemeData(color: Fx.gray200, thickness: 1),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0.6,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Fx.gray200)),
      margin: const EdgeInsets.all(0),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Fx.gray900,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Fx.bodyBgLight,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Fx.gray300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Fx.gray300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Fx.gray400),
      ),
      hintStyle: TextStyle(color: Fx.gray600),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Fx.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Fx.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide.none,
      labelStyle: const TextStyle(color: Fx.gray700),
      backgroundColor: Fx.gray100,
      selectedColor: Fx.primary.withOpacity(.1),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Fx.success),
    tabBarTheme: const TabBarThemeData(
      indicatorColor: Fx.primary,
      labelColor: Fx.gray900,
      unselectedLabelColor: Fx.gray600,
      dividerColor: Fx.gray200,
    ),
    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStateProperty.all(Fx.gray100),
      headingTextStyle: const TextStyle(fontWeight: FontWeight.w700, color: Fx.gray700),
      dataRowMinHeight: 56,
      dividerThickness: 1,
      //dividerColor: Fx.gray200,
    ),
    listTileTheme: const ListTileThemeData(
      selectedColor: Fx.primary,
      iconColor: Fx.gray700,
      textColor: Fx.gray900,
      selectedTileColor: Color(0xFFD8EAFF), // --bs-primary-bg-subtle  :contentReference[oaicite:5]{index=5}
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
      elevation: 6,
    ),
  );
}

ThemeData metronicDark() {
  final textTheme = GoogleFonts.interTextTheme().apply(
    bodyColor: Fx.bodyTextDark,
    displayColor: Fx.bodyTextDark,
  );

  final scheme = const ColorScheme.dark().copyWith(
    primary: Fx.primary,
    secondary: Fx.gray800,
    surface: Fx.bodyBgDark,
    onSurface: Fx.bodyTextDark,
    error: Fx.danger,
    tertiary: Fx.success,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Fx.bodyBgDark,
    textTheme: textTheme,
    dividerTheme: const DividerThemeData(color: Fx.borderDark, thickness: 1),
    cardTheme: CardThemeData(
      color: const Color(0xFF1E2129), // --bs-dark  :contentReference[oaicite:6]{index=6}
      elevation: 0.6,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Fx.borderDark),
      ),
      margin: const EdgeInsets.all(0),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF252F4A), // --bs-secondary-bg (dark)  :contentReference[oaicite:7]{index=7}
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Fx.borderDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Fx.borderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Fx.primary.withOpacity(.6)),
      ),
      hintStyle: const TextStyle(color: Fx.gray500),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF162241), // --bs-tertiary-bg dark  :contentReference[oaicite:8]{index=8}
      labelStyle: const TextStyle(color: Fx.bodyTextDark),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide.none,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Fx.success),
    dataTableTheme: const DataTableThemeData(
      headingRowColor: WidgetStatePropertyAll(Color(0xFF252F4A)),
      //dividerColor: Fx.borderDark,
    ),
    tabBarTheme: const TabBarThemeData(
      indicatorColor: Fx.primary,
      labelColor: Colors.white,
      unselectedLabelColor: Fx.gray500,
      dividerColor: Fx.borderDark,
    ),
  );
}
