import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/app_exception.dart';
import '../../data/weather_repository.dart';
import '../../domain/city.dart';
import '../../domain/forecast.dart';

final class DetailsState extends Equatable {
  const DetailsState({this.forecast, this.isLoading = false, this.error});

  /// Possibly from the cache, while loading or after a failure.
  final Forecast? forecast;
  final bool isLoading;
  final AppError? error;

  @override
  List<Object?> get props => [forecast, isLoading, error];
}

class DetailsCubit extends Cubit<DetailsState> {
  DetailsCubit(this._repository, this._city) : super(const DetailsState());

  final WeatherRepository _repository;
  final City _city;

  Future<void> load() async {
    final cached = state.forecast ?? _repository.cachedForecast(_city);
    emit(DetailsState(forecast: cached, isLoading: true));

    DetailsState result;
    try {
      result = DetailsState(forecast: await _repository.forecast(_city));
    } on AppException catch (error) {
      result = DetailsState(forecast: cached, error: error.error);
    }
    if (!isClosed) emit(result);
  }
}
