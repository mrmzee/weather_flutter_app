import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter_app/core/app_exception.dart';
import 'package:weather_flutter_app/features/weather/presentation/details/details_cubit.dart';

import '../support/fakes.dart';

void main() {
  test('shows the saved forecast when offline', () async {
    final api = FakeWeatherApi();
    final repository = repositoryOf(api, store: MemoryCityStore());
    await DetailsCubit(repository, rasht).load();

    api.error = const AppException(AppError.offline);
    final cubit = DetailsCubit(repository, rasht);
    await cubit.load();

    expect(cubit.state.forecast?.hourly, hasLength(1));
    expect(cubit.state.forecast?.airQuality?.index, 15);
    expect(cubit.state.error, AppError.offline);
  });
}
