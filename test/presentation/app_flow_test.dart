import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter_app/app/app.dart';
import 'package:weather_flutter_app/features/settings/settings.dart';

import '../support/fakes.dart';

void main() {
  WeatherApp app(MemorySettingsStore settings) => WeatherApp(
    repository: repositoryOf(FakeWeatherApi(), store: MemoryCityStore([])),
    settingsStore: settings,
  );

  testWidgets('adds a city and opens its forecast', (tester) async {
    await tester.pumpWidget(app(MemorySettingsStore()));
    await tester.pumpAndSettle();
    expect(find.textContaining('No cities yet'), findsOneWidget);

    await tester.tap(find.text('Add city'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Rasht');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iran'));
    await tester.pumpAndSettle();

    expect(find.text('20°'), findsOneWidget);

    await tester.tap(find.text('20°'));
    await tester.pumpAndSettle();
    expect(find.text('Humidity'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Daily forecast'),
      300,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
    expect(find.text('Next 24 hours'), findsOneWidget);
  });

  testWidgets('switches to Persian and Fahrenheit', (tester) async {
    final settings = MemorySettingsStore();
    await tester.pumpWidget(app(settings));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.tap(find.text('°F'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فارسی'));
    await tester.pumpAndSettle();

    expect(find.text('آب‌وهوا'), findsOneWidget);
    expect(
      settings.settings,
      const Settings(unit: TemperatureUnit.fahrenheit, languageCode: 'fa'),
    );
  });
}
