import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/app_exception.dart';
import '../../data/weather_repository.dart';
import '../../domain/city.dart';
import '../../domain/current_weather.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Shown on first launch.
const defaultCities = [
  City(
    name: 'Tehran',
    persianName: 'تهران',
    countryCode: 'IR',
    latitude: 35.69,
    longitude: 51.39,
  ),
  City(
    name: 'Dubai',
    persianName: 'دبی',
    countryCode: 'AE',
    latitude: 25.27,
    longitude: 55.30,
  ),
  City(
    name: 'London',
    persianName: 'لندن',
    countryCode: 'GB',
    latitude: 51.51,
    longitude: -0.13,
  ),
  City(
    name: 'New York',
    persianName: 'نیویورک',
    countryCode: 'US',
    latitude: 40.71,
    longitude: -74.01,
  ),
];

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeCityAdded>(_onCityAdded);
    on<HomeCityMoved>(_onCityMoved);
    on<HomeCityRemoved>(_onCityRemoved);
    on<HomeCityRestored>(_onCityRestored);
  }

  final WeatherRepository _repository;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    final saved = _repository.savedCities();
    if (saved == null) return _loadDefaults(emit);

    emit(HomeState(cities: saved));
    add(const HomeRefreshed());
  }

  Future<void> _onRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    try {
      if (_repository.savedCities() == null) return await _loadDefaults(emit);

      final (fresh, error) = await _fetch([
        for (final item in state.cities) item.city,
      ]);
      final byId = {for (final item in fresh) item.city.id: item};
      // The list can change while the requests run, so update it in place.
      await _update(emit, [
        for (final item in state.cities) byId[item.city.id] ?? item,
      ], error: error);
    } finally {
      event.done?.complete();
    }
  }

  Future<void> _onCityAdded(
    HomeCityAdded event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final city = await _repository.withNames(event.city);
      final weather = await _repository.current([city]);
      await _update(emit, [
        ...weather,
        ...state.cities.where((item) => item.city.id != city.id),
      ]);
    } on AppException catch (error) {
      emit(HomeState(cities: state.cities, error: error.error));
    }
  }

  Future<void> _onCityMoved(HomeCityMoved event, Emitter<HomeState> emit) {
    final cities = [...state.cities];
    cities.insert(event.to, cities.removeAt(event.from));
    return _update(emit, cities);
  }

  Future<void> _onCityRemoved(HomeCityRemoved event, Emitter<HomeState> emit) =>
      _update(emit, [
        ...state.cities.where((item) => item.city.id != event.weather.city.id),
      ]);

  Future<void> _onCityRestored(
    HomeCityRestored event,
    Emitter<HomeState> emit,
  ) {
    final cities = [...state.cities];
    cities.insert(min(event.index, cities.length), event.weather);
    return _update(emit, cities);
  }

  Future<void> _loadDefaults(Emitter<HomeState> emit) async {
    emit(const HomeState(isLoading: true));
    final (cities, error) = await _fetch(defaultCities);
    // If nothing loaded, nothing is saved and the next refresh tries again.
    if (cities.isEmpty) {
      emit(HomeState(error: error));
      return;
    }
    await _update(emit, cities, error: error);
  }

  Future<(List<CurrentWeather>, AppError?)> _fetch(List<City> cities) async {
    try {
      return (await _repository.current(cities), null);
    } on AppException catch (exception) {
      return (const <CurrentWeather>[], exception.error);
    }
  }

  Future<void> _update(
    Emitter<HomeState> emit,
    List<CurrentWeather> cities, {
    AppError? error,
  }) {
    emit(HomeState(cities: cities, error: error));
    return _repository.saveCities(cities);
  }
}
