import 'package:hive_ce/hive.dart';

import '../domain/city.dart';
import '../domain/current_weather.dart';
import '../domain/forecast.dart';

/// Local storage, so the app has something to show without a connection.
abstract interface class CityStore {
  /// The saved cities in the order the user sees them. Returns `null` if
  /// nothing was ever saved, which means a first launch.
  List<CurrentWeather>? load();

  Future<void> save(List<CurrentWeather> cities);

  Forecast? loadForecast(City city);

  Future<void> saveForecast(City city, Forecast forecast);

  /// Cities picked from the search, newest first.
  List<City> loadRecent();

  Future<void> saveRecent(List<City> cities);
}

class HiveCityStore implements CityStore {
  HiveCityStore(this._box);

  final Box<dynamic> _box;

  @override
  List<CurrentWeather>? load() {
    final saved = _box.get('cities') as List?;
    return saved?.map((json) => CurrentWeather.fromJson(json as Map)).toList();
  }

  @override
  Future<void> save(List<CurrentWeather> cities) =>
      _box.put('cities', [for (final city in cities) city.toJson()]);

  @override
  Forecast? loadForecast(City city) {
    final saved = _box.get('forecast:${city.id}') as Map?;
    return saved == null ? null : Forecast.fromJson(saved);
  }

  @override
  Future<void> saveForecast(City city, Forecast forecast) =>
      _box.put('forecast:${city.id}', forecast.toJson());

  @override
  List<City> loadRecent() => [
    for (final json in _box.get('recent') as List? ?? const [])
      City.fromJson(json as Map),
  ];

  @override
  Future<void> saveRecent(List<City> cities) =>
      _box.put('recent', [for (final city in cities) city.toJson()]);
}
