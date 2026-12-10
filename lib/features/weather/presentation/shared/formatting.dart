import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../../../core/app_exception.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/settings_cubit.dart';
import '../../../settings/settings.dart';
import '../../domain/air_quality.dart';
import '../../domain/weather_condition.dart';

extension WeatherFormatting on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get languageCode => Localizations.localeOf(this).languageCode;

  /// With the digits of the current language.
  String number(num value) => NumberFormat('0.#', languageCode).format(value);

  /// A temperature in the unit the user chose.
  String degrees(int celsius) {
    final unit = select<SettingsCubit, TemperatureUnit>(
      (cubit) => cubit.state.unit,
    );
    return '${number(unit.fromCelsius(celsius))}°';
  }

  String clock(DateTime time) => DateFormat.Hm(languageCode).format(time);

  String weekday(DateTime date) => DateFormat.EEEE(languageCode).format(date);

  /// The date of today, in the Solar Hijri calendar for Persian.
  String fullDate(DateTime date) {
    if (languageCode != 'fa') {
      return DateFormat('EEEE, d MMMM', languageCode).format(date);
    }
    final jalali = Jalali.fromDateTime(date);
    return '${weekday(date)}، ${number(jalali.day)} '
        '${jalali.formatter.mN}';
  }

  String errorMessage(AppError error) => switch (error) {
    AppError.offline => l10n.errorOffline,
    AppError.timeout => l10n.errorTimeout,
    AppError.rateLimited => l10n.errorRateLimited,
    AppError.server => l10n.errorServer,
    AppError.unexpected => l10n.errorUnexpected,
    AppError.locationDisabled => l10n.errorLocationDisabled,
    AppError.locationDenied => l10n.errorLocationDenied,
  };

  String conditionName(WeatherCondition condition) => switch (condition) {
    WeatherCondition.clear => l10n.conditionClear,
    WeatherCondition.mainlyClear => l10n.conditionMainlyClear,
    WeatherCondition.partlyCloudy => l10n.conditionPartlyCloudy,
    WeatherCondition.overcast => l10n.conditionOvercast,
    WeatherCondition.fog => l10n.conditionFog,
    WeatherCondition.drizzle => l10n.conditionDrizzle,
    WeatherCondition.rain => l10n.conditionRain,
    WeatherCondition.showers => l10n.conditionShowers,
    WeatherCondition.snow => l10n.conditionSnow,
    WeatherCondition.storm => l10n.conditionStorm,
  };

  String airQualityName(AirQualityLevel level) => switch (level) {
    AirQualityLevel.good => l10n.airGood,
    AirQualityLevel.fair => l10n.airFair,
    AirQualityLevel.moderate => l10n.airModerate,
    AirQualityLevel.poor => l10n.airPoor,
    AirQualityLevel.veryPoor => l10n.airVeryPoor,
  };
}
