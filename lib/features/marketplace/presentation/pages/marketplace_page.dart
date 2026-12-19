import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/bloc/marketplace_bloc.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_academy_card.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_search_header.dart';
import 'package:eduvia_mobile/router/paths/marketplace_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Home screen in Marketplace Mode: search bar, backend-driven categories,
/// and the public academy catalog.
class MarketplacePage extends StatelessWidget {
  const MarketplacePage({super.key, this.bloc});

  final MarketplaceBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final provided = bloc;
    if (provided != null) {
      return BlocProvider.value(
        value: provided,
        child: const _MarketplaceView(),
      );
    }
    return BlocProvider(
      create: (_) =>
          sl<MarketplaceBloc>()..add(const MarketplaceLoadRequested()),
      child: const _MarketplaceView(),
    );
  }
}

class _MarketplaceView extends StatefulWidget {
  const _MarketplaceView();

  @override
  State<_MarketplaceView> createState() => _MarketplaceViewState();
}

class _MarketplaceViewState extends State<_MarketplaceView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: BlocBuilder<MarketplaceBloc, MarketplaceState>(
        builder: (context, state) {
          return switch (state) {
            MarketplaceInitial() || MarketplaceLoading() => const Loader(
              message: 'Loading Eduvia Marketplace…',
            ),
            MarketplaceFailure(:final message) => Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: EduviaErrorState(
                  message: message,
                  onRetry: () => context.read<MarketplaceBloc>().add(
                    const MarketplaceLoadRequested(),
                  ),
                ),
              ),
            ),
            MarketplaceLoaded() => _buildCatalogBody(context, state),
          };
        },
      ),
    );
  }

  Widget _buildCatalogBody(BuildContext context, MarketplaceLoaded state) {
    final orgs = state.filteredOrganizations;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<MarketplaceBloc>().add(const MarketplaceLoadRequested());
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MarketplaceSearchAndFilters(
              searchController: _searchController,
              categories: state.categories,
              selectedCategory: state.selectedCategory,
              searchQuery: state.searchQuery,
              onSearchChanged: (query) => context.read<MarketplaceBloc>().add(
                MarketplaceSearchChanged(query),
              ),
              onCategorySelected: (category) => context
                  .read<MarketplaceBloc>()
                  .add(MarketplaceCategorySelected(category)),
            ),
          ),
          if (orgs.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: EduviaEmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'No matching academies',
                    description: state.hasActiveFilters
                        ? 'Try a different category, search term, or clear your filters.'
                        : 'Public academies will appear here as soon as they list on the Eduvia Marketplace.',
                    actionLabel: state.hasActiveFilters ? 'Clear filters' : null,
                    onAction: state.hasActiveFilters
                        ? () {
                            _searchController.clear();
                            context.read<MarketplaceBloc>().add(
                              const MarketplaceFiltersCleared(),
                            );
                          }
                        : null,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.crossAxisExtent;
                  final columns = width >= 960
                      ? 3
                      : width >= 580
                      ? 2
                      : 1;
                  final rowCount = (orgs.length / columns).ceil();

                  return SliverList.builder(
                    itemCount: rowCount,
                    itemBuilder: (context, rowIndex) {
                      final start = rowIndex * columns;
                      final rowItems = <MarketplaceOrganization>[
                        for (var c = 0; c < columns; c++)
                          if (start + c < orgs.length) orgs[start + c],
                      ];

                      if (columns == 1) {
                        final org = rowItems.first;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: MarketplaceAcademyCard(
                            organization: org,
                            onTap: () => _openAcademy(context, org),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var c = 0; c < columns; c++) ...[
                              if (c > 0) const SizedBox(width: 16),
                              Expanded(
                                child: c < rowItems.length
                                    ? MarketplaceAcademyCard(
                                        organization: rowItems[c],
                                        onTap: () => _openAcademy(
                                          context,
                                          rowItems[c],
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _openAcademy(BuildContext context, MarketplaceOrganization org) {
    final key = org.slug.isNotEmpty ? org.slug : org.id;
    context.push(MarketplacePaths.academyDetail(key));
  }
}
