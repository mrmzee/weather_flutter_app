import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/theme.dart';
import '../../../domain/city.dart';
import '../../shared/formatting.dart';
import '../popular_cities.dart';
import '../search_cubit.dart';

/// Shown before the user types: recent picks and popular cities.
class SearchSuggestions extends StatelessWidget {
  const SearchSuggestions({
    super.key,
    required this.recent,
    required this.onSelected,
  });

  final List<City> recent;
  final ValueChanged<City> onSelected;

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.titleMedium;
    final language = context.languageCode;

    Widget chips(List<City> cities) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final city in cities)
          ActionChip(
            avatar: Text(city.flag),
            label: Text(city.label(language)),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.outline),
            onPressed: () => onSelected(city),
          ),
      ],
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: Text(context.l10n.recentSearches, style: title)),
              TextButton(
                onPressed: context.read<SearchCubit>().clearRecent,
                child: Text(context.l10n.clear),
              ),
            ],
          ),
          chips(recent),
          const SizedBox(height: 24),
        ],
        Text(context.l10n.popularCities, style: title),
        const SizedBox(height: 12),
        chips(popularCities),
      ],
    );
  }
}
