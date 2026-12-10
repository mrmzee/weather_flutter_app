import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter_app/core/app_exception.dart';
import 'package:weather_flutter_app/features/weather/data/weather_api.dart';
import 'package:weather_flutter_app/features/weather/domain/city.dart';

import '../support/fakes.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.body, [this.status = 200]);

  final Object body;
  final int status;
  late Uri requested;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requested = options.uri;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

WeatherApi _api(_StubAdapter adapter) =>
    WeatherApi(Dio()..httpClientAdapter = adapter);

int _unix(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

Map<String, Object> _place(double temperature) => {
  'utc_offset_seconds': 12600,
  'current': {
    'temperature_2m': temperature,
    'apparent_temperature': 6.2,
    'relative_humidity_2m': 81,
    'wind_speed_10m': 11.6,
    'pressure_msl': 1012.4,
    'visibility': 24000.0,
    'weather_code': 61,
    'is_day': 0,
  },
  'daily': {
    'sunrise': [_unix(DateTime.utc(2026, 1, 1, 4))],
    'sunset': [_unix(DateTime.utc(2026, 1, 1, 14))],
    'uv_index_max': [2.4],
  },
};

Matcher _throwsError(AppError error) =>
    throwsA(isA<AppException>().having((e) => e.error, 'error', error));

void main() {
  const london = City(name: 'London', latitude: 51.51, longitude: -0.13);

  test('reads several cities from one request', () async {
    final adapter = _StubAdapter([_place(8.6), _place(3.2)]);

    final weather = await _api(adapter).fetchCurrent([rasht, london]);

    expect(weather.map((item) => item.temperature), [9, 3]);
    expect(weather.first.windSpeed, 12);
    expect(weather.first.isNight, isTrue);
    expect(weather.first.utcOffset, const Duration(hours: 3, minutes: 30));
    expect(adapter.requested.queryParameters['latitude'], '37.28,51.51');
  });

  test('reads a single city, which comes as an object', () async {
    final weather = await _api(_StubAdapter(_place(8))).fetchCurrent([rasht]);

    expect(weather.single.uvIndex, 2);
  });

  test('moves forecast times to the local time of the city', () async {
    final time = _unix(DateTime.utc(2026, 1, 1, 23));
    final adapter = _StubAdapter({
      'utc_offset_seconds': 3600,
      'hourly': {
        'time': [time],
        'temperature_2m': [4],
        'weather_code': [3],
        'precipitation_probability': [null],
        'is_day': [0],
      },
      'daily': {
        'time': [time],
        'temperature_2m_min': [1],
        'temperature_2m_max': [7],
        'weather_code': [3],
      },
    });

    final forecast = await _api(adapter).fetchForecast(rasht);

    expect(forecast.hourly.single.time, DateTime.utc(2026, 1, 2));
    expect(forecast.daily.single.high, 7);
  });

  test('searches in the language of the app', () async {
    final adapter = _StubAdapter({
      'results': [
        {
          'id': 118743,
          'name': 'رشت',
          'latitude': 37.28,
          'longitude': 49.59,
          'country_code': 'IR',
          'admin1': 'گیلان',
        },
      ],
    });

    final city = (await _api(
      adapter,
    ).searchCities('رشت', language: 'fa')).single;

    expect(city.name, 'رشت');
    expect(city.flag, '🇮🇷');
    expect(adapter.requested.queryParameters['language'], 'fa');
  });

  test('returns nothing when no city matches', () async {
    final cities = await _api(
      _StubAdapter(<String, Object>{}),
    ).searchCities('zzzz', language: 'en');

    expect(cities, isEmpty);
  });

  test('explains the rate limit', () {
    expect(
      _api(
        _StubAdapter(<String, Object>{}, 429),
      ).searchCities('Rasht', language: 'en'),
      _throwsError(AppError.rateLimited),
    );
  });
}
