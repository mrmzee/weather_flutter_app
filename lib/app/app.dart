import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/settings/settings.dart';
import '../features/settings/settings_cubit.dart';
import '../features/settings/settings_store.dart';
import '../features/weather/data/weather_repository.dart';
import '../features/weather/presentation/home/home_bloc.dart';
import '../features/weather/presentation/home/home_screen.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class WeatherApp extends StatelessWidget {
  const WeatherApp({
    super.key,
    required this.repository,
    required this.settingsStore,
  });

  final WeatherRepository repository;
  final SettingsStore settingsStore;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(settingsStore)),
          BlocProvider(
            create: (_) => HomeBloc(repository)..add(const HomeStarted()),
          ),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          builder: (context, settings) => MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            theme: appTheme,
            debugShowCheckedModeBanner: false,
            locale: Locale(settings.languageCode),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        ),
      ),
    );
  }
}
