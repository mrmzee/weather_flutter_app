import 'package:weather_flutter_app/core/app_exception.dart';
import 'package:weather_flutter_app/features/settings/settings.dart';
import 'package:weather_flutter_app/features/settings/settings_store.dart';
import 'package:weather_flutter_app/features/weather/data/city_store.dart';
import 'package:weather_flutter_app/features/weather/data/location_service.dart';
import 'package:weather_flutter_app/features/weather/data/weather_api.dart';
import 'package:weather_flutter_app/features/weather/data/weather_repository.dart';
import 'package:weather_flutter_app/features/weather/domain/air_quality.dart';
import 'package:weather_flutter_app/features/weather/domain/city.dart';
import 'package:weather_flutter_app/features/weather/domain/current_weather.dart';
import 'package:weather_flutter_app/features/weather/domain/forecast.dart';

const rasht = City(
  name: 'Rasht',
  persianName: 'رشت',
  countryCode: 'IR',
  country: 'Iran',
  latitude: 37.28,
  longitude: 49.58,
);

CurrentWeather weatherOf(City city, {int temperature = 20}) => CurrentWeather(
  city: city,
  temperature: temperature,
  feelsLike: temperature,
  humidity: 60,
  windSpeed: 7,
  pressure: 1015,
  visibility: 10000,
  uvIndex: 3,
  conditionCode: 0,
  isNight: false,
  utcOffset: Duration.zero,
  sunrise: DateTime.utc(2026, 1, 1, 7),
  sunset: DateTime.utc(2026, 1, 1, 17),
  fetchedAt: DateTime.utc(2026, 1, 1, 12),
);

class FakeWeatherApi implements WeatherApi {
  int temperature = 20;
  AppException? error;

  void _check() {
    if (error case final error?) throw error;
  }

  @override
  Future<List<CurrentWeather>> fetchCurrent(List<City> cities) async {
    _check();
    return [
      for (final city in cities) weatherOf(city, temperature: temperature),
    ];
  }

  @override
  Future<List<City>> searchCities(
    String query, {
    required String language,
  }) async {
    _check();
    return const [rasht];
  }

  @override
  Future<String> placeName(int placeId, {required String language}) async {
    _check();
    return language == 'fa' ? 'رشت' : 'Rasht';
  }

  @override
  Future<City?> reverseGeocode(
    double latitude,
    double longitude, {
    required String language,
  }) async {
    _check();
    return language == 'fa' ? rasht.withNames(name: 'رشت') : rasht;
  }

  @override
  Future<AirQuality?> fetchAirQuality(City city) async {
    _check();
    return const AirQuality(15);
  }

  @override
  Future<Forecast> fetchForecast(City city) async {
    _check();
    return Forecast(
      hourly: [
        HourlyForecast(
          time: DateTime.utc(2026, 1, 1, 12),
          temperature: 18,
          conditionCode: 0,
          isNight: false,
          rainChance: 30,
        ),
      ],
      daily: [
        DailyForecast(
          date: DateTime.utc(2026),
          low: 12,
          high: 21,
          conditionCode: 3,
        ),
      ],
    );
  }
}

class MemoryCityStore implements CityStore {
  MemoryCityStore([this.cities]);

  List<CurrentWeather>? cities;
  List<City> recent = const [];
  final forecasts = <String, Forecast>{};

  @override
  List<CurrentWeather>? load() => cities;

  @override
  Future<void> save(List<CurrentWeather> cities) async => this.cities = cities;

  @override
  Forecast? loadForecast(City city) => forecasts[city.id];

  @override
  Future<void> saveForecast(City city, Forecast forecast) async =>
      forecasts[city.id] = forecast;

  @override
  List<City> loadRecent() => recent;

  @override
  Future<void> saveRecent(List<City> cities) async => recent = cities;
}

class MemorySettingsStore implements SettingsStore {
  Settings settings = const Settings();

  @override
  Settings load() => settings;

  @override
  Future<void> save(Settings settings) async => this.settings = settings;
}

class FakeLocationService implements LocationService {
  AppException? error;

  @override
  Future<Coordinates> current() async {
    if (error case final error?) throw error;
    return (latitude: rasht.latitude, longitude: rasht.longitude);
  }
}

WeatherRepository repositoryOf(
  FakeWeatherApi api, {
  CityStore? store,
  LocationService? location,
}) => WeatherRepository(
  api: api,
  store: store ?? MemoryCityStore(),
  location: location ?? FakeLocationService(),
);
