// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Weather';

  @override
  String get addCity => 'Add city';

  @override
  String get settings => 'Settings';

  @override
  String get temperatureUnit => 'Temperature unit';

  @override
  String get language => 'Language';

  @override
  String get noCities => 'No cities yet. Add one to see its weather.';

  @override
  String get tryAgain => 'Try again';

  @override
  String cityRemoved(String city) {
    return '$city removed';
  }

  @override
  String get undo => 'Undo';

  @override
  String get searchHint => 'Search for a city';

  @override
  String get noCityFound => 'No city found.';

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get feelsLike => 'Feels like';

  @override
  String get humidity => 'Humidity';

  @override
  String get wind => 'Wind';

  @override
  String get pressure => 'Pressure';

  @override
  String get visibility => 'Visibility';

  @override
  String get airQuality => 'Air quality';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get sunset => 'Sunset';

  @override
  String get next24Hours => 'Next 24 hours';

  @override
  String get dailyForecast => 'Daily forecast';

  @override
  String get today => 'Today';

  @override
  String updatedAt(String time) {
    return 'Updated at $time';
  }

  @override
  String kilometresPerHour(String value) {
    return '$value km/h';
  }

  @override
  String hectopascals(String value) {
    return '$value hPa';
  }

  @override
  String kilometres(String value) {
    return '$value km';
  }

  @override
  String percent(String value) {
    return '$value%';
  }

  @override
  String get airGood => 'Good';

  @override
  String get airFair => 'Fair';

  @override
  String get airModerate => 'Moderate';

  @override
  String get airPoor => 'Poor';

  @override
  String get airVeryPoor => 'Very poor';

  @override
  String get errorOffline => 'Please check your internet connection.';

  @override
  String get errorTimeout => 'The request timed out.';

  @override
  String get errorServer => 'The weather service is not responding.';

  @override
  String get errorUnexpected => 'Something went wrong.';

  @override
  String get errorLocationDisabled => 'Location is turned off on this device.';

  @override
  String get errorLocationDenied => 'Location permission was not granted.';

  @override
  String get conditionClear => 'Clear sky';

  @override
  String get conditionMainlyClear => 'Mainly clear';

  @override
  String get conditionPartlyCloudy => 'Partly cloudy';

  @override
  String get conditionOvercast => 'Overcast';

  @override
  String get conditionFog => 'Fog';

  @override
  String get conditionDrizzle => 'Drizzle';

  @override
  String get conditionRain => 'Rain';

  @override
  String get conditionShowers => 'Rain showers';

  @override
  String get conditionSnow => 'Snow';

  @override
  String get conditionStorm => 'Thunderstorm';

  @override
  String get uvIndex => 'UV index';

  @override
  String get errorRateLimited => 'Too many requests. Try again in a minute.';

  @override
  String get dataAttribution => 'Weather data by Open-Meteo.com';

  @override
  String get popularCities => 'Popular cities';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clear => 'Clear';

  @override
  String get added => 'Added';
}
