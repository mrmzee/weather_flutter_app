import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../app/theme.dart';
import '../../../domain/forecast.dart';
import '../../shared/formatting.dart';
import '../../shared/weather_visuals.dart';
import 'panel.dart';

/// One row per day, with a bar that compares its range to the other days.
class DailyPanel extends StatelessWidget {
  const DailyPanel(this.days, {super.key, required this.today});

  final List<DailyForecast> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();

    final text = Theme.of(context).textTheme;
    final low = days.map((day) => day.low).reduce(min);
    final high = days.map((day) => day.high).reduce(max);
    final range = max(high - low, 1);

    return Panel(
      title: context.l10n.dailyForecast,
      child: Column(
        children: [
          for (final day in days)
            Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(
                    day.date.day == today.day
                        ? context.l10n.today
                        : context.weekday(day.date),
                    style: text.bodyLarge,
                    maxLines: 1,
                  ),
                ),
                Image.asset(
                  weatherAsset(day.condition, isNight: false),
                  width: 38,
                  height: 38,
                  excludeFromSemantics: true,
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    context.degrees(day.low),
                    textAlign: TextAlign.end,
                    style: text.bodyLarge?.copyWith(color: AppColors.muted),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RangeBar(
                    start: (day.low - low) / range,
                    end: (day.high - low) / range,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 36,
                  child: Text(
                    context.degrees(day.high),
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.start, required this.end});

  /// Fractions of the width, from 0 to 1.
  final double start;
  final double end;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final barWidth = max((end - start) * width, 8.0);
        return SizedBox(
          height: 6,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              PositionedDirectional(
                start: min(start * width, width - barWidth),
                width: barWidth,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: const LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [Color(0xff8fd3ff), Color(0xffffd166)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
