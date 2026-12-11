<p align="center">
  <img src="docs/banner.png" alt="Weather: a Flutter weather app in English and Persian" width="100%">
</p>

# Weather

[![CI](https://github.com/mrmzee/weather_flutter_app/actions/workflows/ci.yml/badge.svg)](https://github.com/mrmzee/weather_flutter_app/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A weather app for Android and iOS, in English and Persian. It needs **no API key**: clone and run.

<p>
  <img src="docs/screenshots/home.png" width="19%" alt="Saved cities">
  <img src="docs/screenshots/details.png" width="19%" alt="City details">
  <img src="docs/screenshots/home-fa.png" width="19%" alt="Saved cities in Persian">
  <img src="docs/screenshots/details-fa.png" width="19%" alt="City details in Persian">
  <img src="docs/screenshots/search-fa.png" width="19%" alt="Search in Persian">
</p>

## Features

- Current weather of your cities, with the local time of each
- Next 24 hours with a temperature curve and the chance of rain
- 7-day forecast, air quality, UV index, wind, sunrise and sunset
- Search as you type in English or Persian, with live temperatures, recent searches and suggestions
- Add the city you are in
- Swipe to remove (with undo), long press to reorder, pull to refresh
- Works offline with the last downloaded data
- Persian with a right-to-left layout and Solar Hijri dates
- Celsius or Fahrenheit

## Getting started

You need Flutter 3.47 or newer.

```bash
git clone https://github.com/mrmzee/weather_flutter_app.git
cd weather_flutter_app
flutter run
```

## Architecture

Feature-first, with three layers inside each feature. The UI talks to a repository, never to the network or the database.

```
lib/
├── app/                    # MaterialApp and theme
├── core/                   # Typed errors
├── features/
│   ├── settings/           # Language and temperature unit
│   └── weather/
│       ├── domain/         # Immutable models
│       ├── data/           # API client, storage, location, repository
│       └── presentation/   # home, search, details, shared
└── l10n/                   # English and Persian strings
```

| Concern | Package |
| --- | --- |
| State management | `flutter_bloc` |
| Networking | `dio` |
| Storage | `hive_ce` |
| Location | `geolocator` |
| Localization | `flutter_localizations`, `intl`, `shamsi_date` |

## Tests

```bash
flutter test
```

Unit tests cover the API parsing, storage models, blocs and cubits. Widget tests cover the main flows with fake data sources. CI also checks formatting, runs the analyzer and builds an Android APK.

## Contributing

Issues and pull requests are welcome. Please read the [contributing guide](https://github.com/mrmzee/.github/blob/main/CONTRIBUTING.md) and the [code of conduct](https://github.com/mrmzee/.github/blob/main/CODE_OF_CONDUCT.md). Report vulnerabilities privately, as described in the [security policy](https://github.com/mrmzee/.github/blob/main/SECURITY.md).

## Data and credits

- Weather, air quality and city search: [Open-Meteo](https://open-meteo.com), licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The free service is for non-commercial use.
- City name at your location: [BigDataCloud](https://www.bigdatacloud.com)
- Font: [Vazirmatn](https://github.com/rastikerdar/vazirmatn), SIL Open Font License

## License

[MIT](LICENSE). Changes are listed in the [changelog](CHANGELOG.md).
