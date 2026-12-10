import 'package:flutter_bloc/flutter_bloc.dart';

import 'settings.dart';
import 'settings_store.dart';

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store) : super(_store.load());

  final SettingsStore _store;

  Future<void> setUnit(TemperatureUnit unit) =>
      _apply(state.copyWith(unit: unit));

  Future<void> setLanguage(String languageCode) =>
      _apply(state.copyWith(languageCode: languageCode));

  Future<void> _apply(Settings settings) async {
    await _store.save(settings);
    emit(settings);
  }
}
