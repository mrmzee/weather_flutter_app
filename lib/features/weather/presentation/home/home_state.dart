part of 'home_bloc.dart';

final class HomeState extends Equatable {
  const HomeState({this.cities = const [], this.isLoading = false, this.error});

  final List<CurrentWeather> cities;
  final bool isLoading;

  /// Belongs to one state only, so it is never carried over.
  final AppError? error;

  @override
  List<Object?> get props => [cities, isLoading, error];
}
