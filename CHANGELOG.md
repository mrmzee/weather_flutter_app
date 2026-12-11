# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [2.0.0] - 2026-12-11

### Added

- Details screen with the next 24 hours, a 7-day forecast and air quality.
- Search in English or Persian, current location and recent searches.
- Persian with a right-to-left layout, Celsius or Fahrenheit.
- Tests and continuous integration.

### Changed

- Feature-first architecture with a repository between the UI and the data.
- Open-Meteo replaces OpenWeatherMap, so no API key is needed.
- Vazirmatn replaces the previous font.

### Fixed

- Wrong city added from search, first launch while offline and refresh errors.

### Removed

- The APK committed to the repository.
