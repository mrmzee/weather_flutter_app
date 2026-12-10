import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter_app/features/weather/domain/air_quality.dart';
import 'package:weather_flutter_app/features/weather/domain/current_weather.dart';
import 'package:weather_flutter_app/features/weather/domain/weather_condition.dart';
import 'package:weather_flutter_app/features/weather/presentation/shared/weather_visuals.dart';

import '../support/fakes.dart';

void main() {
  test('groups WMO weather codes', () {
    expect(WeatherCondition.fromCode(0), WeatherCondition.clear);
    expect(WeatherCondition.fromCode(3), WeatherCondition.overcast);
    expect(WeatherCondition.fromCode(48), WeatherCondition.fog);
    expect(WeatherCondition.fromCode(55), WeatherCondition.drizzle);
    expect(WeatherCondition.fromCode(65), WeatherCondition.rain);
    expect(WeatherCondition.fromCode(81), WeatherCondition.showers);
    expect(WeatherCondition.fromCode(86), WeatherCondition.snow);
    expect(WeatherCondition.fromCode(99), WeatherCondition.storm);
  });

  test('grades the air quality index', () {
    expect(const AirQuality(20).level, AirQualityLevel.good);
    expect(const AirQuality(57).level, AirQualityLevel.moderate);
    expect(const AirQuality(130).level, AirQualityLevel.veryPoor);
  });

  test('keeps a city intact through storage', () {
    final weather = weatherOf(rasht);

    expect(CurrentWeather.fromJson(weather.toJson()), weather);
  });

  test('picks night illustrations at night', () {
    expect(
      weatherAsset(WeatherCondition.clear, isNight: true),
      'assets/images/Night_Moon.png',
    );
    expect(
      weatherAsset(WeatherCondition.clear, isNight: false),
      'assets/images/Day_Sun.png',
    );
  });
}
