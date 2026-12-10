part of 'home_bloc.dart';

sealed class HomeEvent {
  const HomeEvent();
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeRefreshed extends HomeEvent {
  const HomeRefreshed({this.done});

  /// Completed when the refresh ends, so the pull indicator can stop.
  final Completer<void>? done;
}

final class HomeCityAdded extends HomeEvent {
  const HomeCityAdded(this.city);

  final City city;
}

final class HomeCityMoved extends HomeEvent {
  const HomeCityMoved(this.from, this.to);

  final int from;

  /// The position after the city was taken out of [from].
  final int to;
}

final class HomeCityRemoved extends HomeEvent {
  const HomeCityRemoved(this.weather);

  final CurrentWeather weather;
}

final class HomeCityRestored extends HomeEvent {
  const HomeCityRestored(this.weather, this.index);

  final CurrentWeather weather;
  final int index;
}
