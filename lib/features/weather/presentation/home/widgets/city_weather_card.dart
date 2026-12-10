import 'package:flutter/material.dart';

import '../../../../../app/theme.dart';
import '../../../domain/current_weather.dart';
import '../../shared/formatting.dart';
import '../../shared/weather_visuals.dart';

class CityWeatherCard extends StatelessWidget {
  const CityWeatherCard({
    super.key,
    required this.weather,
    required this.now,
    required this.onTap,
  });

  final CurrentWeather weather;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.muted);

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: weatherGradient(
            weather.condition,
            isNight: weather.isNight,
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 18, 14, 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weather.city.label(context.languageCode),
                        style: text.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(context.clock(weather.localTime(now)), style: muted),
                      const SizedBox(height: 8),
                      Text(
                        context.degrees(weather.temperature),
                        style: text.displayMedium,
                      ),
                      Text(
                        context.conditionName(weather.condition),
                        style: text.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Hero(
                  tag: 'art-${weather.city.id}',
                  child: Image.asset(
                    weatherAsset(weather.condition, isNight: weather.isNight),
                    width: 124,
                    height: 124,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
