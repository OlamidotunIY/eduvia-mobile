import 'package:eduvia_mobile/core/common/widgets/eduvia_filter_chip.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:flutter/material.dart';

/// Search bar and backend-driven category filter strip for [MarketplacePage].
/// Leaves the category strip empty/hidden whenever the backend returns no
/// categories.
class MarketplaceSearchAndFilters extends StatelessWidget {
  const MarketplaceSearchAndFilters({
    super.key,
    required this.searchController,
    required this.categories,
    required this.selectedCategory,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onCategorySelected,
  });

  final TextEditingController searchController;
  final List<PlatformSubjectCategoryGroup> categories;
  final String? selectedCategory;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            style: textTheme.bodyMedium?.copyWith(color: pallet.foreground),
            decoration: InputDecoration(
              hintText: 'Search academies, subjects, or countries…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        searchController.clear();
                        onSearchChanged('');
                      },
                    )
                  : null,
            ).applyDefaults(context.inputStyles.pill),
          ),
        ),
        if (categories.isNotEmpty) ...[
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                EduviaFilterChip(
                  label: 'All',
                  selected: selectedCategory == null,
                  onTap: () => onCategorySelected(null),
                ),
                const SizedBox(width: 8),
                for (final group in categories) ...[
                  EduviaFilterChip(
                    label: group.category,
                    selected: selectedCategory == group.category,
                    onTap: () => onCategorySelected(
                      selectedCategory == group.category
                          ? null
                          : group.category,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
