import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme.dart';
import '../../data/weather_repository.dart';
import '../../domain/city.dart';
import '../shared/app_background.dart';
import '../shared/formatting.dart';
import '../shared/status_view.dart';
import 'search_cubit.dart';
import 'widgets/search_results.dart';
import 'widgets/search_suggestions.dart';

/// Pops with the chosen [City], or nothing if the user goes back.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Read here: `create` may not depend on inherited widgets.
    final language = context.languageCode;

    return BlocProvider(
      create: (context) =>
          SearchCubit(context.read<WeatherRepository>(), language: language),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _select(City city) async {
    final navigator = Navigator.of(context);
    await context.read<SearchCubit>().select(city);
    if (mounted) navigator.pop(city);
  }

  Future<void> _useLocation() async {
    final navigator = Navigator.of(context);
    final city = await context.read<SearchCubit>().locate();
    if (city != null && mounted) navigator.pop(city);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();

    return AppBackground(
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.addCity)),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: cubit.queryChanged,
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => _controller.text.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            tooltip: context.l10n.clear,
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _controller.clear();
                              cubit.queryChanged('');
                            },
                          ),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _useLocation,
                  icon: const Icon(Icons.my_location),
                  label: Text(context.l10n.useMyLocation),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) => switch (state) {
                  SearchIdle(:final recent) => SearchSuggestions(
                    recent: recent,
                    onSelected: _select,
                  ),
                  SearchLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  SearchFailure(:final error) => StatusView(
                    icon: Icons.cloud_off,
                    message: context.errorMessage(error),
                    actionLabel: context.l10n.tryAgain,
                    onAction: cubit.retry,
                  ),
                  SearchSuccess(:final cities) when cities.isEmpty =>
                    StatusView(
                      icon: Icons.search_off,
                      message: context.l10n.noCityFound,
                    ),
                  SearchSuccess() => SearchResults(
                    state: state,
                    onSelected: _select,
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
