// lib/core/theme/app_theme.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  AppColors._();

  // ── Brand Palette: Deep Navy × Gold ─────────────────────────
  static const Color navyDeep     = Color(0xFF0A0E27);
  static const Color navyMid      = Color(0xFF111530);
  static const Color navyCard     = Color(0xFF161B3D);
  static const Color navyBorder   = Color(0xFF252B50);

  static const Color gold         = Color(0xFFFFB81C);
  static const Color goldLight    = Color(0xFFFFCB5C);
  static const Color goldDark     = Color(0xFFD4990F);

  static const Color emerald      = Color(0xFF00D4A0);
  static const Color rose         = Color(0xFFFF5B7F);
  static const Color lavender     = Color(0xFF8B7FFF);

  // ── Light Theme ──────────────────────────────────────────────
  static const Color lightBg      = Color(0xFFF4F6FB);
  static const Color lightCard    = Color(0xFFFFFFFF);
  static const Color lightBorder  = Color(0xFFE5E9F5);
  static const Color lightText    = Color(0xFF0A0E27);
  static const Color lightSubtext = Color(0xFF7B85A8);

  // ── Utility ──────────────────────────────────────────────────
  static const Color white        = Color(0xFFFFFFFF);
  static const Color success      = Color(0xFF22C55E);
  static const Color warning      = Color(0xFFF59E0B);
  static const Color error        = Color(0xFFEF4444);

  // ── Glassmorphism ────────────────────────────────────────────
  static const Color glassDark    = Color(0x1AFFFFFF);
  static const Color glassLight   = Color(0x80FFFFFF);
  static const Color glassBorder  = Color(0x33FFFFFF);
}

class AppTheme {
  AppTheme._();

  static const String _fontFamily = 'Sora';

  // ════════════════════════════════════════════════════════════
  //  DARK THEME
  // ════════════════════════════════════════════════════════════
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: AppColors.navyDeep,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.navyDeep,
      secondary: AppColors.emerald,
      onSecondary: AppColors.navyDeep,
      error: AppColors.error,
      surface: AppColors.navyCard,
      onSurface: AppColors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navyDeep,
      foregroundColor: AppColors.white,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      titleTextStyle: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      ),
    ),
    cardTheme: widget(
      child: CardTheme(
        color: AppColors.navyCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.navyBorder, width: 1),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navyDeep,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        elevation: 0,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.navyCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.navyBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.navyBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      labelStyle: const TextStyle(color: AppColors.lightSubtext, fontFamily: _fontFamily),
      hintStyle: const TextStyle(color: AppColors.navyBorder, fontFamily: _fontFamily),
    ),
    textTheme: _buildTextTheme(AppColors.white),
    dividerTheme: const DividerThemeData(color: AppColors.navyBorder, thickness: 1),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.navyDeep,
      shape: CircleBorder(),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.navyMid,
      selectedItemColor: AppColors.gold,
      unselectedItemColor: AppColors.lightSubtext,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );

  // ════════════════════════════════════════════════════════════
  //  LIGHT THEME
  // ════════════════════════════════════════════════════════════
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: AppColors.lightBg,
    colorScheme: const ColorScheme.light(
      primary: AppColors.navyDeep,
      onPrimary: AppColors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.navyDeep,
      error: AppColors.error,
      surface: AppColors.lightCard,
      onSurface: AppColors.lightText,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.lightBg,
      foregroundColor: AppColors.lightText,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      titleTextStyle: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.lightText,
      ),
    ),
    cardTheme: widget(
      child: CardTheme(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.navyDeep,
        foregroundColor: AppColors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.navyDeep, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.lightSubtext, fontFamily: _fontFamily),
    ),
    textTheme: _buildTextTheme(AppColors.lightText),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.navyDeep,
      foregroundColor: AppColors.white,
      shape: CircleBorder(),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.lightCard,
      selectedItemColor: AppColors.navyDeep,
      unselectedItemColor: AppColors.lightSubtext,
    ),
  );

  static TextTheme _buildTextTheme(Color base) => TextTheme(
    displayLarge:  TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: base, fontFamily: _fontFamily),
    displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: base, fontFamily: _fontFamily),
    headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: base, fontFamily: _fontFamily),
    headlineMedium:TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: base, fontFamily: _fontFamily),
    titleLarge:    TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: base, fontFamily: _fontFamily),
    titleMedium:   TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: base, fontFamily: _fontFamily),
    bodyLarge:     TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: base, fontFamily: _fontFamily),
    bodyMedium:    TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: base, fontFamily: _fontFamily),
    bodySmall:     TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: base.withOpacity(0.6), fontFamily: _fontFamily),
    labelLarge:    TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: base, fontFamily: _fontFamily),
  );
  
  static CardThemeData? widget({required CardTheme child}) {}
}
