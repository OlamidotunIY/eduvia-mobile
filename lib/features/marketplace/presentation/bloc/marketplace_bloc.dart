import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/domain/usecases/marketplace_usecases.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'marketplace_event.dart';
part 'marketplace_state.dart';

class MarketplaceBloc extends Bloc<MarketplaceEvent, MarketplaceState> {
  MarketplaceBloc({required LoadMarketplaceCatalog loadCatalog})
    : _loadCatalog = loadCatalog,
      super(const MarketplaceInitial()) {
    on<MarketplaceLoadRequested>(_onLoadRequested);
    on<MarketplaceSearchChanged>(_onSearchChanged);
    on<MarketplaceCategorySelected>(_onCategorySelected);
    on<MarketplaceFiltersUpdated>(_onFiltersUpdated);
    on<MarketplaceFiltersCleared>(_onFiltersCleared);
  }

  final LoadMarketplaceCatalog _loadCatalog;

  Future<void> _onLoadRequested(
    MarketplaceLoadRequested event,
    Emitter<MarketplaceState> emit,
  ) async {
    final prev = state is MarketplaceLoaded ? state as MarketplaceLoaded : null;
    if (prev == null) emit(const MarketplaceLoading());

    final result = await _loadCatalog(NoParams());
    result.fold(
      (failure) => emit(MarketplaceFailure(failure.message)),
      (catalog) {
        final searchQuery = prev?.searchQuery ?? '';
        final selectedCategory = prev?.selectedCategory;
        final hiringOnly = prev?.hiringOnly ?? false;
        final tuitionOnly = prev?.tuitionOnly ?? false;

        emit(
          _buildLoaded(
            allOrganizations: catalog.organizations,
            categories: catalog.categories,
            selectedCategory: selectedCategory,
            searchQuery: searchQuery,
            hiringOnly: hiringOnly,
            tuitionOnly: tuitionOnly,
          ),
        );
      },
    );
  }

  void _onSearchChanged(
    MarketplaceSearchChanged event,
    Emitter<MarketplaceState> emit,
  ) {
    final current = state;
    if (current is! MarketplaceLoaded) return;
    emit(
      _buildLoaded(
        allOrganizations: current.allOrganizations,
        categories: current.categories,
        selectedCategory: current.selectedCategory,
        searchQuery: event.query,
        hiringOnly: current.hiringOnly,
        tuitionOnly: current.tuitionOnly,
      ),
    );
  }

  void _onCategorySelected(
    MarketplaceCategorySelected event,
    Emitter<MarketplaceState> emit,
  ) {
    final current = state;
    if (current is! MarketplaceLoaded) return;
    emit(
      _buildLoaded(
        allOrganizations: current.allOrganizations,
        categories: current.categories,
        selectedCategory: event.category,
        searchQuery: current.searchQuery,
        hiringOnly: current.hiringOnly,
        tuitionOnly: current.tuitionOnly,
      ),
    );
  }

  void _onFiltersUpdated(
    MarketplaceFiltersUpdated event,
    Emitter<MarketplaceState> emit,
  ) {
    final current = state;
    if (current is! MarketplaceLoaded) return;
    emit(
      _buildLoaded(
        allOrganizations: current.allOrganizations,
        categories: current.categories,
        selectedCategory: current.selectedCategory,
        searchQuery: current.searchQuery,
        hiringOnly: event.hiringOnly ?? current.hiringOnly,
        tuitionOnly: event.tuitionOnly ?? current.tuitionOnly,
      ),
    );
  }

  void _onFiltersCleared(
    MarketplaceFiltersCleared event,
    Emitter<MarketplaceState> emit,
  ) {
    final current = state;
    if (current is! MarketplaceLoaded) return;
    emit(
      _buildLoaded(
        allOrganizations: current.allOrganizations,
        categories: current.categories,
        selectedCategory: null,
        searchQuery: '',
        hiringOnly: false,
        tuitionOnly: false,
      ),
    );
  }

  MarketplaceLoaded _buildLoaded({
    required List<MarketplaceOrganization> allOrganizations,
    required List<PlatformSubjectCategoryGroup> categories,
    required String? selectedCategory,
    required String searchQuery,
    required bool hiringOnly,
    required bool tuitionOnly,
  }) {
    final categoryGroup = selectedCategory == null
        ? null
        : categories
              .where((group) => group.category == selectedCategory)
              .firstOrNull;
    final categorySubjects = categoryGroup?.subjectNames ?? const <String>[];

    final filtered = allOrganizations
        .where((org) {
          if (hiringOnly && !org.acceptingTeachers) return false;
          if (tuitionOnly && !org.hasPlans) return false;
          if (selectedCategory != null &&
              !org.matchesCategory(
                categorySubjects.isEmpty ? [selectedCategory] : categorySubjects,
              )) {
            return false;
          }
          if (!org.matchesSearch(searchQuery)) return false;
          return true;
        })
        .toList(growable: false);

    return MarketplaceLoaded(
      allOrganizations: allOrganizations,
      filteredOrganizations: filtered,
      categories: categories,
      selectedCategory: selectedCategory,
      searchQuery: searchQuery,
      hiringOnly: hiringOnly,
      tuitionOnly: tuitionOnly,
    );
  }
}
