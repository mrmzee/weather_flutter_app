import 'package:flutter/material.dart';

abstract final class AppColors {
  static const backgroundTop = Color(0xff1b1e3c);
  static const backgroundBottom = Color(0xff2e2a5e);
  static const accent = Color(0xff8b6cf0);
  static const surface = Color(0x14ffffff);
  static const outline = Color(0x1fffffff);
  static const muted = Color(0xb3ffffff);
  static const danger = Color(0xffd9485f);
}

TextStyle _text(double size, [FontWeight weight = FontWeight.w400]) =>
    TextStyle(
      fontFamily: 'Vazirmatn',
      fontSize: size,
      fontWeight: weight,
      height: 1.25,
      color: Colors.white,
    );

final appTheme = ThemeData(
  fontFamily: 'Vazirmatn',
  scaffoldBackgroundColor: Colors.transparent,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    brightness: Brightness.dark,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.transparent,
    scrolledUnderElevation: 0,
    centerTitle: true,
    titleTextStyle: _text(20, FontWeight.w700),
  ),
  snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  textTheme: TextTheme(
    displayLarge: _text(88, FontWeight.w700),
    displayMedium: _text(52, FontWeight.w700),
    headlineMedium: _text(30, FontWeight.w700),
    titleLarge: _text(20, FontWeight.w700),
    titleMedium: _text(17, FontWeight.w700),
    bodyLarge: _text(16),
    bodyMedium: _text(14),
  ),
);
