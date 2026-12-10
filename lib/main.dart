import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'features/settings/settings_store.dart';
import 'features/weather/data/city_store.dart';
import 'features/weather/data/location_service.dart';
import 'features/weather/data/weather_api.dart';
import 'features/weather/data/weather_repository.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox<dynamic>('weather');

  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  final repository = WeatherRepository(
    api: WeatherApi(dio),
    store: HiveCityStore(box),
    location: const DeviceLocationService(),
  );

  runApp(
    WeatherApp(
      repository: repository,
      settingsStore: HiveSettingsStore(
        box,
        deviceLanguage: binding.platformDispatcher.locale.languageCode,
      ),
    ),
  );
}
