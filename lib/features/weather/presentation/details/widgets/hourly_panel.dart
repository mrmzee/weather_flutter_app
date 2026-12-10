import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../app/theme.dart';
import '../../../domain/forecast.dart';
import '../../shared/formatting.dart';
import '../../shared/weather_visuals.dart';
import 'panel.dart';

const _columnWidth = 64.0;
const _chartHeight = 56.0;

/// The next 24 hours with a temperature curve and the chance of rain.
class HourlyPanel extends StatelessWidget {
  const HourlyPanel(this.entries, {super.key});

  final List<HourlyForecast> entries;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.muted);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    Widget row(Widget Function(HourlyForecast entry) cell) => Row(
      children: [
        for (final entry in entries)
          SizedBox(
            width: _columnWidth,
            child: Center(child: cell(entry)),
          ),
      ],
    );

    return Panel(
      title: context.l10n.next24Hours,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: entries.length * _columnWidth,
          child: Column(
            children: [
              row((e) => Text(context.clock(e.time), style: muted)),
              row(
                (e) => Image.asset(
                  weatherAsset(e.condition, isNight: e.isNight),
                  width: 46,
                  height: 46,
                  excludeFromSemantics: true,
                ),
              ),
              row(
                (e) => Text(
                  context.degrees(e.temperature),
                  style: text.titleMedium,
                ),
              ),
              CustomPaint(
                size: Size(entries.length * _columnWidth, _chartHeight),
                painter: _CurvePainter([
                  for (final e in entries) e.temperature,
                ], mirrored: rtl),
              ),
              row(
                (e) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.water_drop,
                      size: 12,
                      color: Color(0xff8fd3ff),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      context.l10n.percent(context.number(e.rainChance)),
                      style: muted?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  const _CurvePainter(this.values, {required this.mirrored});

  final List<int> values;

  /// Time runs from right to left in right-to-left languages.
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final low = values.reduce(min);
    final range = max(values.reduce(max) - low, 1);

    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          mirrored
              ? size.width - (i + 0.5) * _columnWidth
              : (i + 0.5) * _columnWidth,
          size.height - 8 - (values[i] - low) / range * (size.height - 16),
        ),
    ];

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final from = points[i - 1];
      final to = points[i];
      final middle = (from.dx + to.dx) / 2;
      line.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
    }

    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xffffd166),
    );
    final dot = Paint()..color = Colors.white;
    for (final point in points) {
      canvas.drawCircle(point, 3.5, dot);
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.values != values || old.mirrored != mirrored;
}
