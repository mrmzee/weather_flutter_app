import 'package:dio/dio.dart';

import '../../../core/app_exception.dart';
import '../domain/air_quality.dart';
import '../domain/city.dart';
import '../domain/current_weather.dart';
import '../domain/forecast.dart';

/// Weather, geocoding and air quality from https://open-meteo.com, and reverse
/// geocoding from https://www.bigdatacloud.com. Neither needs an API key.
class WeatherApi {
  const WeatherApi(this._dio);

  final Dio _dio;

  static const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';
  static const _searchUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  static const _placeUrl = 'https://geocoding-api.open-meteo.com/v1/get';
  static const _airUrl =
      'https://air-quality-api.open-meteo.com/v1/air-quality';
  static const _reverseUrl =
      'https://api.bigdatacloud.net/data/reverse-geocode-client';

  /// Matches names in [language], so `رشت` works as well as `Rasht`.
  Future<List<City>> searchCities(String query, {required String language}) =>
      _get(
        _searchUrl,
        {'name': query, 'count': 10, 'language': language},
        (data) => [
          // `results` is missing when nothing matches.
          for (final json in ((data as Map)['results'] as List? ?? const []))
            _city(json as Map),
        ],
      );

  /// The name of a place in another language.
  Future<String> placeName(int placeId, {required String language}) => _get(
    _placeUrl,
    {'id': placeId, 'language': language},
    (data) => (data as Map)['name'] as String,
  );

  /// The city at these coordinates, or `null` if there is none.
  Future<City?> reverseGeocode(
    double latitude,
    double longitude, {
    required String language,
  }) => _get(
    _reverseUrl,
    {
      'latitude': latitude,
      'longitude': longitude,
      'localityLanguage': language,
    },
    (data) {
      final json = data as Map;
      final name = [
        json['city'],
        json['locality'],
      ].whereType<String>().where((value) => value.isNotEmpty).firstOrNull;
      if (name == null) return null;
      return City(
        name: name,
        latitude: latitude,
        longitude: longitude,
        countryCode: json['countryCode'] as String? ?? '',
        country: json['countryName'] as String? ?? '',
        state: json['principalSubdivision'] as String? ?? '',
      );
    },
  );

  /// The weather of several cities with one request.
  Future<List<CurrentWeather>> fetchCurrent(List<City> cities) async {
    if (cities.isEmpty) return const [];
    return _get(
      _forecastUrl,
      {
        'latitude': cities.map((city) => city.latitude).join(','),
        'longitude': cities.map((city) => city.longitude).join(','),
        'current':
            'temperature_2m,apparent_temperature,relative_humidity_2m,'
            'wind_speed_10m,pressure_msl,visibility,weather_code,is_day',
        'daily': 'sunrise,sunset,uv_index_max',
        'forecast_days': 1,
        'timezone': 'auto',
        'timeformat': 'unixtime',
      },
      (data) {
        // One location is an object, several are a list.
        final places = data is List ? data : [data];
        return [
          for (var i = 0; i < cities.length; i++)
            _current(cities[i], places[i] as Map),
        ];
      },
    );
  }

  Future<Forecast> fetchForecast(City city) => _get(
    _forecastUrl,
    {
      'latitude': city.latitude,
      'longitude': city.longitude,
      'hourly':
          'temperature_2m,weather_code,precipitation_probability,'
          'is_day',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'forecast_hours': 24,
      'forecast_days': 7,
      'timezone': 'auto',
      'timeformat': 'unixtime',
    },
    (data) {
      final json = data as Map;
      final offset = Duration(seconds: json['utc_offset_seconds'] as int);
      final hourly = json['hourly'] as Map;
      final daily = json['daily'] as Map;
      DateTime local(Object? seconds) => _time(seconds).add(offset);

      return Forecast(
        hourly: [
          for (var i = 0; i < (hourly['time'] as List).length; i++)
            HourlyForecast(
              time: local((hourly['time'] as List)[i]),
              temperature: _round((hourly['temperature_2m'] as List)[i]),
              conditionCode: _round((hourly['weather_code'] as List)[i]),
              isNight: (hourly['is_day'] as List)[i] == 0,
              rainChance: _round(
                (hourly['precipitation_probability'] as List)[i] ?? 0,
              ),
            ),
        ],
        daily: [
          for (var i = 0; i < (daily['time'] as List).length; i++)
            DailyForecast(
              date: local((daily['time'] as List)[i]),
              low: _round((daily['temperature_2m_min'] as List)[i]),
              high: _round((daily['temperature_2m_max'] as List)[i]),
              conditionCode: _round((daily['weather_code'] as List)[i]),
            ),
        ],
      );
    },
  );

  Future<AirQuality?> fetchAirQuality(City city) => _get(
    _airUrl,
    {
      'latitude': city.latitude,
      'longitude': city.longitude,
      'current': 'european_aqi',
    },
    (data) {
      final index = ((data as Map)['current'] as Map)['european_aqi'];
      return index == null ? null : AirQuality(_round(index));
    },
  );

  static City _city(Map<dynamic, dynamic> json) => City(
    name: json['name'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    countryCode: json['country_code'] as String? ?? '',
    country: json['country'] as String? ?? '',
    state: json['admin1'] as String? ?? '',
    placeId: json['id'] as int?,
  );

  static CurrentWeather _current(City city, Map<dynamic, dynamic> json) {
    final current = json['current'] as Map;
    final daily = json['daily'] as Map;
    return CurrentWeather(
      city: city,
      temperature: _round(current['temperature_2m']),
      feelsLike: _round(current['apparent_temperature']),
      humidity: _round(current['relative_humidity_2m']),
      windSpeed: _round(current['wind_speed_10m']),
      pressure: _round(current['pressure_msl']),
      visibility: _round(current['visibility'] ?? 10000),
      uvIndex: _round((daily['uv_index_max'] as List).first ?? 0),
      conditionCode: _round(current['weather_code']),
      isNight: current['is_day'] == 0,
      utcOffset: Duration(seconds: json['utc_offset_seconds'] as int),
      sunrise: _time((daily['sunrise'] as List).first),
      sunset: _time((daily['sunset'] as List).first),
      fetchedAt: DateTime.now().toUtc(),
    );
  }

  static int _round(Object? value) => (value as num).round();

  /// Unix time in seconds to UTC.
  static DateTime _time(Object? seconds) => DateTime.fromMillisecondsSinceEpoch(
    (seconds as num).toInt() * 1000,
    isUtc: true,
  );

  Future<T> _get<T>(
    String url,
    Map<String, dynamic> query,
    T Function(Object? data) parse,
  ) async {
    try {
      final response = await _dio.get<Object?>(url, queryParameters: query);
      return parse(response.data);
    } on DioException catch (error) {
      throw AppException(_classify(error));
    } catch (_) {
      throw const AppException(AppError.unexpected);
    }
  }

  static AppError _classify(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => AppError.timeout,
    DioExceptionType.badResponse when error.response?.statusCode == 429 =>
      AppError.rateLimited,
    DioExceptionType.badResponse => AppError.server,
    _ => AppError.offline,
  };
}
