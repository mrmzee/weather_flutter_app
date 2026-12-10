import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/theme.dart';
import '../../../domain/city.dart';
import '../../home/home_bloc.dart';
import '../../shared/formatting.dart';
import '../../shared/weather_visuals.dart';
import '../search_cubit.dart';

class SearchResults extends StatelessWidget {
  const SearchResults({
    super.key,
    required this.state,
    required this.onSelected,
  });

  final SearchSuccess state;
  final ValueChanged<City> onSelected;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<HomeBloc, Set<String>>(
      (bloc) => {for (final item in bloc.state.cities) item.city.id},
    );

    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: state.cities.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final city = state.cities[index];
        return _ResultTile(
          city: city,
          state: state,
          isSaved: saved.contains(city.id),
          onTap: () => onSelected(city),
        );
      },
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.city,
    required this.state,
    required this.isSaved,
    required this.onTap,
  });

  final City city;
  final SearchSuccess state;
  final bool isSaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final weather = state.weather[city.id];

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Text(city.flag, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      _highlight(city.name, state.query),
                      style: text.titleMedium,
                    ),
                    Text(
                      city.region,
                      style: text.bodyMedium?.copyWith(color: AppColors.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (isSaved)
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 14,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 4),
                          Text(context.l10n.added, style: text.bodyMedium),
                        ],
                      ),
                  ],
                ),
              ),
              if (weather != null) ...[
                Image.asset(
                  weatherAsset(weather.condition, isNight: weather.isNight),
                  width: 40,
                  height: 40,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 8),
                Text(
                  context.degrees(weather.temperature),
                  style: text.titleLarge,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Marks the part of [name] that matches the query.
  static TextSpan _highlight(String name, String query) {
    final start = name.toLowerCase().indexOf(query.toLowerCase());
    final end = start + query.length;
    if (start < 0 || end > name.length) return TextSpan(text: name);
    return TextSpan(
      children: [
        TextSpan(text: name.substring(0, start)),
        TextSpan(
          text: name.substring(start, end),
          style: const TextStyle(color: Color(0xffc9b8ff)),
        ),
        TextSpan(text: name.substring(end)),
      ],
    );
  }
}
