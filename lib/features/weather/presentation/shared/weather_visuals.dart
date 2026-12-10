import 'package:flutter/material.dart';

import '../../domain/weather_condition.dart';

/// The illustration of a condition.
String weatherAsset(WeatherCondition condition, {required bool isNight}) {
  final name = switch (condition) {
    WeatherCondition.storm => 'Storm',
    WeatherCondition.drizzle ||
    WeatherCondition.rain ||
    WeatherCondition.showers => 'Rain',
    WeatherCondition.snow => 'Snow',
    WeatherCondition.fog => 'Wind',
    WeatherCondition.clear => isNight ? 'Moon' : 'Sun',
    WeatherCondition.mainlyClear ||
    WeatherCondition.partlyCloudy ||
    WeatherCondition.overcast => 'Clouds',
  };
  return 'assets/images/${isNight ? 'Night' : 'Day'}_$name.png';
}

/// Background colors that follow the sky.
LinearGradient weatherGradient(
  WeatherCondition condition, {
  required bool isNight,
}) {
  final colors = switch (condition) {
    WeatherCondition.storm => const [Color(0xff3b3561), Color(0xff23203f)],
    WeatherCondition.drizzle ||
    WeatherCondition.rain ||
    WeatherCondition.showers => const [Color(0xff3d5a80), Color(0xff293a5c)],
    WeatherCondition.snow => const [Color(0xff6d8cb8), Color(0xff47608c)],
    WeatherCondition.fog => const [Color(0xff5d6b85), Color(0xff3c465c)],
    WeatherCondition.clear || WeatherCondition.mainlyClear when isNight =>
      const [Color(0xff4a3a9a), Color(0xff2a2466)],
    WeatherCondition.clear || WeatherCondition.mainlyClear => const [
      Color(0xff3f87e0),
      Color(0xff4a5fc4),
    ],
    _ when isNight => const [Color(0xff46457a), Color(0xff2c2c54)],
    _ => const [Color(0xff5a7bbd), Color(0xff47548f)],
  };
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: colors,
  );
}
