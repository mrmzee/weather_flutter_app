import 'package:equatable/equatable.dart';

import 'air_quality.dart';
import 'weather_condition.dart';

/// One hour of the forecast, in the city's local time.
class HourlyForecast extends Equatable {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.conditionCode,
    required this.isNight,
    required this.rainChance,
  });

  factory HourlyForecast.fromJson(Map<dynamic, dynamic> json) => HourlyForecast(
    time: DateTime.parse(json['time'] as String),
    temperature: json['temperature'] as int,
    conditionCode: json['conditionCode'] as int,
    isNight: json['isNight'] as bool,
    rainChance: json['rainChance'] as int,
  );

  final DateTime time;
  final int temperature;
  final int conditionCode;
  final bool isNight;

  /// Percent.
  final int rainChance;

  WeatherCondition get condition => WeatherCondition.fromCode(conditionCode);

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'temperature': temperature,
    'conditionCode': conditionCode,
    'isNight': isNight,
    'rainChance': rainChance,
  };

  @override
  List<Object?> get props => [
    time,
    temperature,
    conditionCode,
    isNight,
    rainChance,
  ];
}

class DailyForecast extends Equatable {
  const DailyForecast({
    required this.date,
    required this.low,
    required this.high,
    required this.conditionCode,
  });

  factory DailyForecast.fromJson(Map<dynamic, dynamic> json) => DailyForecast(
    date: DateTime.parse(json['date'] as String),
    low: json['low'] as int,
    high: json['high'] as int,
    conditionCode: json['conditionCode'] as int,
  );

  /// The calendar day in the city.
  final DateTime date;
  final int low;
  final int high;
  final int conditionCode;

  WeatherCondition get condition => WeatherCondition.fromCode(conditionCode);

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'low': low,
    'high': high,
    'conditionCode': conditionCode,
  };

  @override
  List<Object?> get props => [date, low, high, conditionCode];
}

class Forecast extends Equatable {
  const Forecast({required this.hourly, required this.daily, this.airQuality});

  factory Forecast.fromJson(Map<dynamic, dynamic> json) {
    final air = json['airQuality'] as int?;
    return Forecast(
      hourly: [
        for (final hour in (json['hourly'] as List).cast<Map>())
          HourlyForecast.fromJson(hour),
      ],
      daily: [
        for (final day in (json['daily'] as List).cast<Map>())
          DailyForecast.fromJson(day),
      ],
      airQuality: air == null ? null : AirQuality(air),
    );
  }

  /// The next 24 hours.
  final List<HourlyForecast> hourly;

  /// The coming week, starting today.
  final List<DailyForecast> daily;

  final AirQuality? airQuality;

  Forecast withAirQuality(AirQuality? airQuality) =>
      Forecast(hourly: hourly, daily: daily, airQuality: airQuality);

  Map<String, dynamic> toJson() => {
    'hourly': [for (final hour in hourly) hour.toJson()],
    'daily': [for (final day in daily) day.toJson()],
    'airQuality': airQuality?.index,
  };

  @override
  List<Object?> get props => [hourly, daily, airQuality];
}
