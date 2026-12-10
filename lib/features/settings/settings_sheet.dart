import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import 'settings.dart';
import 'settings_cubit.dart';

Future<void> showSettingsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _SettingsSheet(),
    );

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsCubit>().state;
    final cubit = context.read<SettingsCubit>();
    final title = Theme.of(context).textTheme.titleMedium;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.temperatureUnit, style: title),
            const SizedBox(height: 10),
            SegmentedButton<TemperatureUnit>(
              segments: const [
                ButtonSegment(
                  value: TemperatureUnit.celsius,
                  label: Text('°C', textDirection: TextDirection.ltr),
                ),
                ButtonSegment(
                  value: TemperatureUnit.fahrenheit,
                  label: Text('°F', textDirection: TextDirection.ltr),
                ),
              ],
              selected: {settings.unit},
              onSelectionChanged: (value) => cubit.setUnit(value.single),
            ),
            const SizedBox(height: 20),
            Text(l10n.language, style: title),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'fa', label: Text('فارسی')),
              ],
              selected: {settings.languageCode},
              onSelectionChanged: (value) => cubit.setLanguage(value.single),
            ),
            const SizedBox(height: 20),
            // Required by the CC BY 4.0 license of the data.
            Text(
              l10n.dataAttribution,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
