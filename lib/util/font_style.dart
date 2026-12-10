import 'package:flutter/material.dart';
import 'package:weather_flutter_app/util/colors.dart';

class MyThemes {
  static final appTheme = ThemeData(
    scaffoldBackgroundColor: MyColors.purple,
    colorScheme: const ColorScheme.dark(),
    primaryColor: MyColors.purple,
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: 'Vazirmatn',
        fontWeight: FontWeight.w700,
        fontSize: 88,
        height: 1,
        color: MyColors.white,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 33,
        height: 1,
        color: MyColors.white,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 18,
        height: 1,
        color: MyColors.white,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Vazirmatn',
        fontWeight: FontWeight.w700,
        fontSize: 30,
        height: 1,
        color: MyColors.white,
      ),
    ),
  );
}
