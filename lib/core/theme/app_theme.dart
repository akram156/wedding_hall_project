import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

class AppTheme {
  // Figma Selection Colors
  static const Color primaryMaroon = Color(
    0xFF501012,
  ); // #501012 - Brand Primary
  static const Color dustyRose = Color(
    0xFF8C2B36,
  ); // #8C2B36 - Secondary / Accent
  static const Color appBackground = Color(
    0xFFF6F1E9,
  ); // #F6F1E9 - App / Scaffold Background
  static const Color navBarBackground = Color(
    0xFFF7EDE2,
  ); // #F7EDE2 - Bottom Nav Bar Background
  static const Color whiteSurface = Color(
    0xFFFFFFFF,
  ); // #FFFFFF - Card / Surface
  static const Color lightIvory = Color(
    0xFFE9DCD1,
  ); // #E9DCD1 - Secondary Surface / Border
  static const Color oliveGreen = Color(
    0xFF68744B,
  ); // #68744B - Hall price accent

  // Light ColorScheme matching Figma design
  static const ColorScheme lightColorScheme = ColorScheme.light(
    primary: primaryMaroon,
    onPrimary: Colors.white,
    secondary: dustyRose,
    onSecondary: Colors.white,
    tertiary: oliveGreen,
    onTertiary: Colors.white,
    surface: whiteSurface,
    onSurface: primaryMaroon,
    surfaceContainerHighest: lightIvory,
    outline: lightIvory,
  );

  // Dark ColorScheme matching Afrah palette in dark mode
  static const ColorScheme darkColorScheme = ColorScheme.dark(
    primary: Color(0xFFE8A2A8),
    onPrimary: primaryMaroon,
    secondary: Color(0xFFD6757F),
    onSecondary: Colors.white,
    // Placeholder accent for dark mode; adjust when the dark palette is finalized.
    tertiary: Color(0xFFB5C291),
    onTertiary: primaryMaroon,
    surface: Color(0xFF231215),
    onSurface: appBackground,
    surfaceContainerHighest: Color(0xFF351B20),
    outline: Color(0xFF4A272D),
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: lightColorScheme,
    scaffoldBackgroundColor: appBackground,
    cardTheme: const CardThemeData(
      color: whiteSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: navBarBackground,
      selectedItemColor: primaryMaroon,
      unselectedItemColor: dustyRose,
      elevation: 0,
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: darkColorScheme,
    scaffoldBackgroundColor: const Color(0xFF140809),
    cardTheme: const CardThemeData(
      color: Color(0xFF231215),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF1B0D0F),
      selectedItemColor: Color(0xFFE8A2A8),
      unselectedItemColor: Color(0xFFB07D84),
      elevation: 0,
    ),
  );
}
