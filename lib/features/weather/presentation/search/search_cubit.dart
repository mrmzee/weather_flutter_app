import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/app_exception.dart';
import '../../data/weather_repository.dart';
import '../../domain/city.dart';
import '../../domain/current_weather.dart';

sealed class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

/// Nothing typed yet.
final class SearchIdle extends SearchState {
  const SearchIdle([this.recent = const []]);

  final List<City> recent;

  @override
  List<Object?> get props => [recent];
}

final class SearchLoading extends SearchState {
  const SearchLoading();
}

final class SearchSuccess extends SearchState {
  const SearchSuccess(this.query, this.cities, [this.weather = const {}]);

  final String query;
  final List<City> cities;

  /// Current weather by city id. Arrives after the results.
  final Map<String, CurrentWeather> weather;

  @override
  List<Object?> get props => [query, cities, weather];
}

final class SearchFailure extends SearchState {
  const SearchFailure(this.error);

  final AppError error;

  @override
  List<Object?> get props => [error];
}

/// Searches while the user types, after a short pause.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(
    this._repository, {
    required this.language,
    this.debounce = const Duration(milliseconds: 350),
  }) : super(SearchIdle(_repository.recentSearches()));

  final WeatherRepository _repository;
  final String language;
  final Duration debounce;

  Timer? _timer;
  String _query = '';

  void queryChanged(String query) {
    final normalized = normalize(query);
    if (normalized == _query) return;
    _query = normalized;
    _timer?.cancel();

    if (normalized.length < 2) {
      emit(SearchIdle(_repository.recentSearches()));
      return;
    }
    emit(const SearchLoading());
    _timer = Timer(debounce, () => _search(normalized));
  }

  /// Persian text is often typed with the Arabic forms of two letters.
  static String normalize(String query) => query
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک');

  /// Remembers the city the user picked.
  Future<void> select(City city) => _repository.remember(city);

  Future<void> clearRecent() async {
    await _repository.clearRecentSearches();
    if (!isClosed) emit(const SearchIdle());
  }

  /// The city where the device is, or `null` if it cannot be found.
  Future<City?> locate() async {
    _timer?.cancel();
    _query = '';
    emit(const SearchLoading());
    try {
      return await _repository.cityHere();
    } on AppException catch (error) {
      if (!isClosed) emit(SearchFailure(error.error));
      return null;
    }
  }

  void retry() {
    if (_query.isEmpty) {
      emit(SearchIdle(_repository.recentSearches()));
      return;
    }
    emit(const SearchLoading());
    _search(_query);
  }

  Future<void> _search(String query) async {
    // An answer to an older query must not replace a newer one.
    bool isStale() => isClosed || query != _query;

    final List<City> cities;
    try {
      cities = await _repository.search(query, language: language);
    } on AppException catch (error) {
      if (!isStale()) emit(SearchFailure(error.error));
      return;
    }
    if (isStale()) return;
    emit(SearchSuccess(query, cities));

    try {
      final weather = await _repository.current(cities);
      if (isStale()) return;
      emit(
        SearchSuccess(query, cities, {
          for (final item in weather) item.city.id: item,
        }),
      );
    } on AppException {
      // The results are useful without temperatures.
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
