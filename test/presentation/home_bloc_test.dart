import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter_app/core/app_exception.dart';
import 'package:weather_flutter_app/features/weather/presentation/home/home_bloc.dart';

import '../support/fakes.dart';

void main() {
  late FakeWeatherApi api;

  setUp(() => api = FakeWeatherApi());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<HomeBloc> start(MemoryCityStore store) async {
    final bloc = HomeBloc(repositoryOf(api, store: store))
      ..add(const HomeStarted());
    await settle();
    return bloc;
  }

  test('loads and saves the default cities on first launch', () async {
    final store = MemoryCityStore();
    final bloc = await start(store);

    expect(bloc.state.cities.map((item) => item.city), defaultCities);
    expect(store.cities, bloc.state.cities);
  });

  test('saves nothing when the first launch is offline', () async {
    api.error = const AppException(AppError.offline);
    final store = MemoryCityStore();
    final bloc = await start(store);

    expect(bloc.state.error, AppError.offline);
    expect(store.cities, isNull);
  });

  test('keeps the saved weather when a refresh fails', () async {
    api.error = const AppException(AppError.offline);
    final bloc = await start(MemoryCityStore([weatherOf(rasht)]));

    expect(bloc.state.cities, [weatherOf(rasht)]);
    expect(bloc.state.error, AppError.offline);
  });

  test('updates temperatures on refresh', () async {
    final bloc = await start(MemoryCityStore([weatherOf(rasht)]));

    api.temperature = 5;
    final done = Completer<void>();
    bloc.add(HomeRefreshed(done: done));
    await done.future;

    expect(bloc.state.cities.single.temperature, 5);
  });

  test('adds a city only once', () async {
    final bloc = await start(MemoryCityStore([]));
    bloc
      ..add(const HomeCityAdded(rasht))
      ..add(const HomeCityAdded(rasht));
    await settle();

    expect(bloc.state.cities, hasLength(1));
  });

  test('removes a city and restores it', () async {
    final store = MemoryCityStore([weatherOf(rasht)]);
    final bloc = await start(store);

    bloc.add(HomeCityRemoved(weatherOf(rasht)));
    await settle();
    expect(store.cities, isEmpty);

    bloc.add(HomeCityRestored(weatherOf(rasht), 0));
    await settle();
    expect(store.cities, [weatherOf(rasht)]);
  });

  test('keeps the order the user chose', () async {
    final tehran = weatherOf(defaultCities.first);
    final store = MemoryCityStore([weatherOf(rasht), tehran]);
    final bloc = await start(store);

    bloc.add(const HomeCityMoved(0, 1));
    await settle();

    expect(store.cities!.map((item) => item.city.name), ['Tehran', 'Rasht']);
  });
}
