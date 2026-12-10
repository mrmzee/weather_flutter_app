import 'package:hive_ce/hive.dart';

import 'settings.dart';

abstract interface class SettingsStore {
  Settings load();

  Future<void> save(Settings settings);
}

class HiveSettingsStore implements SettingsStore {
  HiveSettingsStore(this._box, {required String deviceLanguage})
    : _defaultLanguage = Settings.languages.contains(deviceLanguage)
          ? deviceLanguage
          : 'en';

  final Box<dynamic> _box;
  final String _defaultLanguage;

  @override
  Settings load() => Settings(
    unit: TemperatureUnit.values.byName(
      _box.get('unit', defaultValue: TemperatureUnit.celsius.name) as String,
    ),
    languageCode:
        _box.get('language', defaultValue: _defaultLanguage) as String,
  );

  @override
  Future<void> save(Settings settings) => _box.putAll({
    'unit': settings.unit.name,
    'language': settings.languageCode,
  });
}
