import '../../../core/app_exception.dart';
import '../domain/air_quality.dart';
import '../domain/city.dart';
import '../domain/current_weather.dart';
import '../domain/forecast.dart';
import 'city_store.dart';
import 'location_service.dart';
import 'weather_api.dart';

/// The single source of weather data for the presentation layer.
class WeatherRepository {
  WeatherRepository({
    required WeatherApi api,
    required CityStore store,
    required LocationService location,
  }) : _api = api,
       _store = store,
       _location = location;

  static const _recentLimit = 6;

  final WeatherApi _api;
  final CityStore _store;
  final LocationService _location;

  List<CurrentWeather>? savedCities() => _store.load();

  Future<void> saveCities(List<CurrentWeather> cities) => _store.save(cities);

  Future<List<CurrentWeather>> current(List<City> cities) =>
      _api.fetchCurrent(cities);

  Future<List<City>> search(String query, {required String language}) =>
      _api.searchCities(query, language: language);

  /// Fills in the English and Persian names, so a saved city reads well after
  /// the language changes. Keeps the city as it is if that fails.
  Future<City> withNames(City city) async {
    final placeId = city.placeId;
    if (placeId == null) return city;
    try {
      final (name, persianName) = await (
        _api.placeName(placeId, language: 'en'),
        _api.placeName(placeId, language: 'fa'),
      ).wait;
      return city.withNames(name: name, persianName: persianName);
    } catch (_) {
      return city;
    }
  }

  Future<City> cityHere() async {
    final (:latitude, :longitude) = await _location.current();
    final city = await _api.reverseGeocode(latitude, longitude, language: 'en');
    if (city == null) throw const AppException(AppError.unexpected);
    try {
      final persian = await _api.reverseGeocode(
        latitude,
        longitude,
        language: 'fa',
      );
      return city.withNames(name: city.name, persianName: persian?.name);
    } on AppException {
      return city;
    }
  }

  List<City> recentSearches() => _store.loadRecent();

  Future<void> remember(City city) => _store.saveRecent(
    [
      city,
      ..._store.loadRecent().where((other) => other.id != city.id),
    ].take(_recentLimit).toList(),
  );

  Future<void> clearRecentSearches() => _store.saveRecent(const []);

  Forecast? cachedForecast(City city) => _store.loadForecast(city);

  Future<Forecast> forecast(City city) async {
    // Air quality is a bonus, so its failure must not hide the forecast.
    final air = _api
        .fetchAirQuality(city)
        .then<AirQuality?>((value) => value)
        .onError<AppException>((_, _) => null);
    final forecast = (await _api.fetchForecast(city)).withAirQuality(await air);
    await _store.saveForecast(city, forecast);
    return forecast;
  }
}
