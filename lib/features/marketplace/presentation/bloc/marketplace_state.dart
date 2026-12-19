part of 'marketplace_bloc.dart';

@immutable
sealed class MarketplaceState {
  const MarketplaceState();
}

final class MarketplaceInitial extends MarketplaceState {
  const MarketplaceInitial();
}

final class MarketplaceLoading extends MarketplaceState {
  const MarketplaceLoading();
}

final class MarketplaceLoaded extends MarketplaceState {
  const MarketplaceLoaded({
    required this.allOrganizations,
    required this.filteredOrganizations,
    required this.categories,
    this.selectedCategory,
    this.searchQuery = '',
    this.hiringOnly = false,
    this.tuitionOnly = false,
  });

  final List<MarketplaceOrganization> allOrganizations;
  final List<MarketplaceOrganization> filteredOrganizations;
  final List<PlatformSubjectCategoryGroup> categories;
  final String? selectedCategory;
  final String searchQuery;
  final bool hiringOnly;
  final bool tuitionOnly;

  bool get hasActiveFilters =>
      selectedCategory != null ||
      searchQuery.trim().isNotEmpty ||
      hiringOnly ||
      tuitionOnly;
}

final class MarketplaceFailure extends MarketplaceState {
  const MarketplaceFailure(this.message);

  final String message;
}
