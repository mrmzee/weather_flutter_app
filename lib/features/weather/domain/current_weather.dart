import 'package:equatable/equatable.dart';

import 'city.dart';
import 'weather_condition.dart';

/// The last known weather of a city. Temperatures are in degrees Celsius.
class CurrentWeather extends Equatable {
  const CurrentWeather({
    required this.city,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.visibility,
    required this.uvIndex,
    required this.conditionCode,
    required this.isNight,
    required this.utcOffset,
    required this.sunrise,
    required this.sunset,
    required this.fetchedAt,
  });

  factory CurrentWeather.fromJson(Map<dynamic, dynamic> json) => CurrentWeather(
    city: City.fromJson(json['city'] as Map),
    temperature: json['temperature'] as int,
    feelsLike: json['feelsLike'] as int,
    humidity: json['humidity'] as int,
    windSpeed: json['windSpeed'] as int,
    pressure: json['pressure'] as int,
    visibility: json['visibility'] as int,
    uvIndex: json['uvIndex'] as int,
    conditionCode: json['conditionCode'] as int,
    isNight: json['isNight'] as bool,
    utcOffset: Duration(seconds: json['utcOffset'] as int),
    sunrise: DateTime.parse(json['sunrise'] as String),
    sunset: DateTime.parse(json['sunset'] as String),
    fetchedAt: DateTime.parse(json['fetchedAt'] as String),
  );

  final City city;
  final int temperature;
  final int feelsLike;

  /// Percent.
  final int humidity;

  /// Kilometres per hour.
  final int windSpeed;

  /// Hectopascals at sea level.
  final int pressure;

  /// Metres.
  final int visibility;

  /// The maximum of the day.
  final int uvIndex;

  final int conditionCode;
  final bool isNight;
  final Duration utcOffset;

  /// UTC.
  final DateTime sunrise;

  /// UTC.
  final DateTime sunset;

  /// When the data was downloaded, UTC.
  final DateTime fetchedAt;

  WeatherCondition get condition => WeatherCondition.fromCode(conditionCode);

  DateTime localTime(DateTime now) => now.toUtc().add(utcOffset);

  Map<String, dynamic> toJson() => {
    'city': city.toJson(),
    'temperature': temperature,
    'feelsLike': feelsLike,
    'humidity': humidity,
    'windSpeed': windSpeed,
    'pressure': pressure,
    'visibility': visibility,
    'uvIndex': uvIndex,
    'conditionCode': conditionCode,
    'isNight': isNight,
    'utcOffset': utcOffset.inSeconds,
    'sunrise': sunrise.toIso8601String(),
    'sunset': sunset.toIso8601String(),
    'fetchedAt': fetchedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    city,
    temperature,
    feelsLike,
    humidity,
    windSpeed,
    pressure,
    visibility,
    uvIndex,
    conditionCode,
    isNight,
    utcOffset,
    sunrise,
    sunset,
    fetchedAt,
  ];
}
