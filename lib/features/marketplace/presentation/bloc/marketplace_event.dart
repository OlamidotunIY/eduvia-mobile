part of 'marketplace_bloc.dart';

@immutable
sealed class MarketplaceEvent {
  const MarketplaceEvent();
}

final class MarketplaceLoadRequested extends MarketplaceEvent {
  const MarketplaceLoadRequested();
}

final class MarketplaceSearchChanged extends MarketplaceEvent {
  const MarketplaceSearchChanged(this.query);

  final String query;
}

final class MarketplaceCategorySelected extends MarketplaceEvent {
  const MarketplaceCategorySelected(this.category);

  final String? category;
}

final class MarketplaceFiltersUpdated extends MarketplaceEvent {
  const MarketplaceFiltersUpdated({
    this.hiringOnly,
    this.tuitionOnly,
  });

  final bool? hiringOnly;
  final bool? tuitionOnly;
}

final class MarketplaceFiltersCleared extends MarketplaceEvent {
  const MarketplaceFiltersCleared();
}
