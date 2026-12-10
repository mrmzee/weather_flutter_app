import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme.dart';
import '../../data/weather_repository.dart';
import '../../domain/current_weather.dart';
import '../home/home_bloc.dart';
import '../shared/formatting.dart';
import '../shared/status_view.dart';
import '../shared/weather_visuals.dart';
import 'details_cubit.dart';
import 'widgets/daily_panel.dart';
import 'widgets/hourly_panel.dart';
import 'widgets/metrics_grid.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.weather});

  final CurrentWeather weather;

  @override
  Widget build(BuildContext context) {
    // Follow refreshes of the home list while the screen is open.
    final current = context.select<HomeBloc, CurrentWeather>(
      (bloc) => bloc.state.cities.firstWhere(
        (item) => item.city.id == weather.city.id,
        orElse: () => weather,
      ),
    );

    return BlocProvider(
      create: (context) =>
          DetailsCubit(context.read<WeatherRepository>(), weather.city)..load(),
      child: _DetailsView(current),
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView(this.weather);

  final CurrentWeather weather;

  Future<void> _refresh(BuildContext context) {
    context.read<HomeBloc>().add(const HomeRefreshed());
    return context.read<DetailsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = context.watch<DetailsCubit>().state;
    final forecast = state.forecast;
    final error = state.error;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: weatherGradient(weather.condition, isNight: weather.isNight),
      ),
      child: Scaffold(
        appBar: AppBar(title: Text(weather.city.label(context.languageCode))),
        body: RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
            children: [
              Hero(
                tag: 'art-${weather.city.id}',
                child: Image.asset(
                  weatherAsset(weather.condition, isNight: weather.isNight),
                  height: 160,
                  excludeFromSemantics: true,
                ),
              ),
              Text(
                context.degrees(weather.temperature),
                textAlign: TextAlign.center,
                style: text.displayLarge,
              ),
              Text(
                context.conditionName(weather.condition),
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.updatedAt(
                  context.clock(weather.fetchedAt.toLocal()),
                ),
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              MetricsGrid(weather, airQuality: forecast?.airQuality),
              if (forecast != null) ...[
                HourlyPanel(forecast.hourly),
                DailyPanel(
                  forecast.daily,
                  today: weather.localTime(DateTime.now()),
                ),
              ],
              if (state.isLoading && forecast == null)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (error != null)
                StatusView(
                  icon: Icons.cloud_off,
                  message: context.errorMessage(error),
                  actionLabel: context.l10n.tryAgain,
                  onAction: context.read<DetailsCubit>().load,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
