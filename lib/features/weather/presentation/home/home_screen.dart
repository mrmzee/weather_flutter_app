import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme.dart';
import '../../../settings/settings_sheet.dart';
import '../../domain/city.dart';
import '../../domain/current_weather.dart';
import '../details/details_screen.dart';
import '../search/search_screen.dart';
import '../shared/app_background.dart';
import '../shared/formatting.dart';
import '../shared/status_view.dart';
import 'home_bloc.dart';
import 'widgets/city_weather_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppLifecycleListener _lifecycle;
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // Fresh data when the user comes back, and clocks that keep moving.
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<HomeBloc>().add(const HomeRefreshed()),
    );
    _clock = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clock.cancel();
    super.dispose();
  }

  Future<void> _addCity() async {
    final bloc = context.read<HomeBloc>();
    final city = await Navigator.of(
      context,
    ).push<City>(MaterialPageRoute(builder: (_) => const SearchScreen()));
    if (city != null) bloc.add(HomeCityAdded(city));
  }

  Future<void> _refresh() {
    final done = Completer<void>();
    context.read<HomeBloc>().add(HomeRefreshed(done: done));
    return done.future;
  }

  void _open(CurrentWeather weather) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => DetailsScreen(weather: weather)),
    );
  }

  void _remove(CurrentWeather weather, int index) {
    final bloc = context.read<HomeBloc>()..add(HomeCityRemoved(weather));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.cityRemoved(weather.city.label(context.languageCode)),
          ),
          persist: false,
          action: SnackBarAction(
            label: context.l10n.undo,
            onPressed: () => bloc.add(HomeCityRestored(weather, index)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addCity,
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: Text(context.l10n.addCity),
        ),
        body: SafeArea(
          bottom: false,
          child: BlocConsumer<HomeBloc, HomeState>(
            listenWhen: (previous, current) =>
                current.error != null && current.cities.isNotEmpty,
            listener: (context, state) => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(context.errorMessage(state.error!))),
              ),
            builder: (context, state) => RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  const SliverToBoxAdapter(child: _Header()),
                  _content(state),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(HomeState state) {
    if (state.isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.cities.isEmpty) {
      final error = state.error;
      return SliverFillRemaining(
        hasScrollBody: false,
        child: error == null
            ? StatusView(
                icon: Icons.location_city,
                message: context.l10n.noCities,
              )
            : StatusView(
                icon: Icons.cloud_off,
                message: context.errorMessage(error),
                actionLabel: context.l10n.tryAgain,
                onAction: _refresh,
              ),
      );
    }

    final now = DateTime.now();
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
      sliver: SliverReorderableList(
        itemCount: state.cities.length,
        onReorderItem: (from, to) =>
            context.read<HomeBloc>().add(HomeCityMoved(from, to)),
        proxyDecorator: (child, _, _) =>
            Material(color: Colors.transparent, child: child),
        // A long press drags a card, a swipe removes it.
        itemBuilder: (context, index) {
          final weather = state.cities[index];
          return ReorderableDelayedDragStartListener(
            key: ValueKey(weather.city.id),
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Dismissible(
                key: ValueKey(weather.city.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => _remove(weather, index),
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsetsDirectional.only(end: 28),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                child: CityWeatherCard(
                  weather: weather,
                  now: now,
                  onTap: () => _open(weather),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 12, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.appTitle, style: text.headlineMedium),
                Text(
                  context.fullDate(DateTime.now()),
                  style: text.bodyLarge?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => showSettingsSheet(context),
            tooltip: context.l10n.settings,
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
    );
  }
}
