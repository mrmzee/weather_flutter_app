import 'package:equatable/equatable.dart';

enum TemperatureUnit {
  celsius,
  fahrenheit;

  int fromCelsius(int value) =>
      this == celsius ? value : (value * 9 / 5 + 32).round();
}

class Settings extends Equatable {
  const Settings({
    this.unit = TemperatureUnit.celsius,
    this.languageCode = 'en',
  });

  static const languages = ['en', 'fa'];

  final TemperatureUnit unit;
  final String languageCode;

  Settings copyWith({TemperatureUnit? unit, String? languageCode}) => Settings(
    unit: unit ?? this.unit,
    languageCode: languageCode ?? this.languageCode,
  );

  @override
  List<Object?> get props => [unit, languageCode];
}
