import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppTheme {
  // Monochrome Dark Palette
  static const Color backgroundBlack = Color(0xFF000000); // Pure Black
  static const Color surfaceCharcoal = Color(
    0xFF1A1A1A,
  ); // Charcoal for cards/inputs
  static const Color primaryWhite = Color(0xFFFFFFFF); // White text/icons
  static const Color secondaryGrey = Color(0xFFCCCCCC); // Secondary text
  static const Color borderGrey = Color(0xFF333333); // Subtle borders
  static const Color textGrey = Color(0xFF888888); // Hints/Disabled
  static const Color accentRed = Color(0xFFCF6679); // Error/Recording

  // Static Accessors with GetX
  static ColorScheme get colors => Theme.of(Get.context!).colorScheme;
  static TextTheme get textStyles => Theme.of(Get.context!).textTheme;

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: backgroundBlack,
      colorScheme: const ColorScheme.dark(
        surface: backgroundBlack,
        primary: primaryWhite,
        primaryContainer: borderGrey,
        secondary: secondaryGrey,
        secondaryContainer: surfaceCharcoal,
        error: accentRed,
        onPrimary: backgroundBlack,
        onPrimaryContainer: primaryWhite,
        onSecondary: backgroundBlack,
        onSecondaryContainer: primaryWhite,
        onSurface: primaryWhite,
        onSurfaceVariant: textGrey,
        onError: backgroundBlack,
        outline: borderGrey,
        outlineVariant: textGrey,
        inverseSurface: primaryWhite,
        inversePrimary: backgroundBlack,
        shadow: backgroundBlack,
        surfaceContainerHighest: surfaceCharcoal,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundBlack,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: primaryWhite,
          fontWeight: FontWeight.bold,
          fontSize: 20,
          fontFamily: 'Space Mono',
          letterSpacing: 1.0,
        ),
        iconTheme: IconThemeData(color: primaryWhite),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceCharcoal,
        hintStyle: const TextStyle(color: textGrey, fontFamily: 'Inter'),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryWhite),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryWhite,
          foregroundColor: backgroundBlack,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            fontFamily: 'Space Mono',
          ),
          elevation: 0,
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: primaryWhite,
        selectionColor: borderGrey,
        selectionHandleColor: primaryWhite,
      ),
      cardTheme: CardThemeData(
        color: surfaceCharcoal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(
          color: primaryWhite,
          fontSize: 16,
          fontFamily: 'Inter',
        ),
        bodyMedium: TextStyle(
          color: secondaryGrey,
          fontSize: 14,
          fontFamily: 'Inter',
        ),
        titleLarge: TextStyle(
          color: primaryWhite,
          fontWeight: FontWeight.bold,
          fontSize: 22,
          fontFamily: 'Space Mono',
        ),
      ),
      dividerColor: borderGrey,
      shadowColor: backgroundBlack,
      splashColor: const Color(0x33FFFFFF),
      highlightColor: const Color(0x1AFFFFFF),
      hoverColor: const Color(0x0DFFFFFF),
      focusColor: const Color(0x1AFFFFFF),
      disabledColor: const Color(0x66FFFFFF),
      unselectedWidgetColor: textGrey,
      visualDensity: VisualDensity.compact,
      tabBarTheme: const TabBarThemeData(
        indicatorColor: primaryWhite,
        labelColor: primaryWhite,
        unselectedLabelColor: textGrey,
      ),
    );
  }
}
