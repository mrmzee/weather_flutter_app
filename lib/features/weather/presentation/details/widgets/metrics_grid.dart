import 'package:flutter/material.dart';

import '../../../../../app/theme.dart';
import '../../../domain/current_weather.dart';
import '../../../domain/air_quality.dart';
import '../../shared/formatting.dart';
import 'panel.dart';

class MetricsGrid extends StatelessWidget {
  const MetricsGrid(this.weather, {super.key, this.airQuality});

  final CurrentWeather weather;
  final AirQuality? airQuality;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final air = airQuality;
    String time(DateTime utc) => context.clock(weather.localTime(utc));

    final metrics = [
      (Icons.thermostat, l10n.feelsLike, context.degrees(weather.feelsLike)),
      (
        Icons.water_drop_outlined,
        l10n.humidity,
        l10n.percent(context.number(weather.humidity)),
      ),
      (
        Icons.air,
        l10n.wind,
        l10n.kilometresPerHour(context.number(weather.windSpeed)),
      ),
      (
        Icons.speed,
        l10n.pressure,
        l10n.hectopascals(context.number(weather.pressure)),
      ),
      (
        Icons.visibility_outlined,
        l10n.visibility,
        l10n.kilometres(context.number((weather.visibility / 1000).round())),
      ),
      (Icons.wb_sunny_outlined, l10n.uvIndex, context.number(weather.uvIndex)),
      (Icons.wb_twilight, l10n.sunrise, time(weather.sunrise)),
      (Icons.nights_stay_outlined, l10n.sunset, time(weather.sunset)),
      (
        Icons.eco_outlined,
        l10n.airQuality,
        air == null
            ? '—'
            : '${context.airQualityName(air.level)} (${context.number(air.index)})',
      ),
    ];
    final text = Theme.of(context).textTheme;

    return Panel(
      child: Column(
        children: [
          for (var row = 0; row < metrics.length; row += 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  for (final (icon, label, value) in metrics.skip(row).take(2))
                    Expanded(
                      child: Row(
                        children: [
                          Icon(icon, color: AppColors.muted),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: text.bodyMedium?.copyWith(
                                    color: AppColors.muted,
                                  ),
                                ),
                                Text(value, style: text.titleMedium),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
