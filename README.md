# Weather App

A Flutter weather app with city search, a personal list of cities and offline storage. Data comes from [OpenWeatherMap](https://openweathermap.org/api).

[![Stars](https://img.shields.io/github/stars/mrmzee/weather_flutter_app?style=flat-square)](https://github.com/mrmzee/weather_flutter_app/stargazers)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)

<p>
  <img src="github_media/Screenshot_1704692846.png" width="260" alt="Home screen with the list of saved cities" />
  &nbsp;&nbsp;
  <img src="github_media/Screenshot_1704692828.png" width="260" alt="City search results" />
</p>

## Features

- Current temperature, conditions and local time for each saved city
- City search with region and country, so cities with the same name are easy to tell apart
- Add cities to the home screen, swipe to remove them
- Pull to refresh
- Saved cities are stored on the device with Hive
- Illustrations that change with the weather and with day or night

On first launch the list starts with Tehran, Dubai, London and New York.

## Download

[Download the demo APK](https://github.com/mrmzee/weather_flutter_app/raw/main/github_media/weather%20moon.apk) (Android)

## Tech stack

| Area | Package |
| --- | --- |
| State management | [flutter_bloc](https://pub.dev/packages/flutter_bloc), [equatable](https://pub.dev/packages/equatable) |
| Networking | [dio](https://pub.dev/packages/dio) |
| Local storage | [hive](https://pub.dev/packages/hive), [shared_preferences](https://pub.dev/packages/shared_preferences) |
| Dependency injection | [get_it](https://pub.dev/packages/get_it) |
| Error handling | [dartz](https://pub.dev/packages/dartz) |
| Date formatting | [intl](https://pub.dev/packages/intl) |

## Project structure

```
lib/
├── bloc/      # Home and search BLoCs
├── data/      # Data sources, repositories and models
├── di/        # Dependency registration
├── ui/        # Screens
├── widgets/   # Reusable widgets
└── util/      # Colors, text styles and helpers
```

The UI talks to BLoCs, BLoCs talk to repositories, and repositories talk to a remote (OpenWeatherMap) or local (Hive) data source.

## Getting started

You need Flutter with Dart 3.2.2 or newer, and a free [OpenWeatherMap API key](https://home.openweathermap.org/api_keys).

1. Clone the repository:

   ```bash
   git clone https://github.com/mrmzee/weather_flutter_app.git
   cd weather_flutter_app
   ```

2. Put your API key in `lib/util/weather_key.dart`:

   ```dart
   const apiKey = 'YOUR_API_KEY';
   ```

3. Install the packages and run the app:

   ```bash
   flutter pub get
   flutter run
   ```

## Design

The UI is based on this [Figma community design](https://www.figma.com/file/Rdklv04Pfd8tz8vlNkjUT0/Weather-App-UI-Design-(Community)?type=design&node-id=2-1397&mode=design&t=IK6EyKq8dlGGIzav-0).

## Contributing

Issues and pull requests are welcome. Please check the existing issues first and open pull requests against `main`.

## Acknowledgements

Thanks to [Amir Ahmad Adibi](https://github.com/amirahmadadibi), Saman Farzane and [Soheyl Farzane](https://github.com/soheylfarzane) for their help.

## License

The source code is released under the [MIT License](LICENSE). The bundled [Vazirmatn](https://github.com/rastikerdar/vazirmatn) font is under the [SIL Open Font License](assets/fonts/OFL.txt). Design assets keep their own licenses.

## Author

[Mohammadreza Mohammadzadeh](https://github.com/mrmzee)
