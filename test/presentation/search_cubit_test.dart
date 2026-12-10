import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter_app/core/app_exception.dart';
import 'package:weather_flutter_app/features/weather/presentation/search/search_cubit.dart';

import '../support/fakes.dart';

void main() {
  SearchCubit cubit({MemoryCityStore? store, FakeLocationService? location}) =>
      SearchCubit(
        repositoryOf(FakeWeatherApi(), store: store, location: location),
        language: 'en',
        debounce: Duration.zero,
      );

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 1));

  test('stays idle for a single letter', () {
    final search = cubit()..queryChanged('r');

    expect(search.state, const SearchIdle());
  });

  test('shows results with their current weather', () async {
    final search = cubit()..queryChanged('rasht');
    await settle();

    final state = search.state as SearchSuccess;
    expect(state.cities, [rasht]);
    expect(state.weather[rasht.id]?.temperature, 20);
  });

  test('drops a pending search when the field is cleared', () async {
    final search = cubit()
      ..queryChanged('rasht')
      ..queryChanged('');
    await settle();

    expect(search.state, const SearchIdle());
  });

  test('turns Arabic letters into Persian ones', () {
    expect(SearchCubit.normalize('  كي  '), 'کی');
  });

  test('remembers picked cities once', () async {
    final store = MemoryCityStore();
    final search = cubit(store: store);

    await search.select(rasht);
    await search.select(rasht);

    expect(store.recent, [rasht]);
    expect(cubit(store: store).state, const SearchIdle([rasht]));
  });

  test('finds the city where the device is', () async {
    expect(await cubit().locate(), rasht);
  });

  test('explains a refused location permission', () async {
    final location = FakeLocationService()
      ..error = const AppException(AppError.locationDenied);
    final search = cubit(location: location);

    expect(await search.locate(), isNull);
    expect(search.state, const SearchFailure(AppError.locationDenied));
  });
}
