import 'package:equatable/equatable.dart';

enum AirQualityLevel { good, fair, moderate, poor, veryPoor }

/// The European Air Quality Index. Lower is better.
class AirQuality extends Equatable {
  const AirQuality(this.index);

  final int index;

  AirQualityLevel get level => switch (index) {
    <= 20 => AirQualityLevel.good,
    <= 40 => AirQualityLevel.fair,
    <= 60 => AirQualityLevel.moderate,
    <= 80 => AirQualityLevel.poor,
    _ => AirQualityLevel.veryPoor,
  };

  @override
  List<Object?> get props => [index];
}
