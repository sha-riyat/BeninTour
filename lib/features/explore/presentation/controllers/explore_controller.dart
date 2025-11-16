import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:benin_tour/core/config/app_config.dart';
import '../../domain/entities/place.dart';
import '../../domain/repositories/places_repository.dart';

final exploreControllerProvider =
    StateNotifierProvider.autoDispose<ExploreController, ExploreState>((ref) {
      return ExploreController(ref);
    });

class ExploreController extends StateNotifier<ExploreState> {
  ExploreController(this._ref) : super(const ExploreState.loading()) {
    _loadPlaces();
  }

  final Ref _ref;

  Future<void> _loadPlaces() async {
    try {
      final places = await _ref.read(placesRepositoryProvider).getPlaces();
      state = state.copyWith(
        isLoading: false,
        allPlaces: places,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  void onSearchChanged(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void onCategorySelected(String category) {
    state = state.copyWith(selectedCategory: category);
  }
}

class ExploreState {
  const ExploreState({
    required this.allPlaces,
    required this.searchQuery,
    required this.selectedCategory,
    required this.isLoading,
    this.errorMessage,
  });

  const ExploreState.loading()
    : this(
        allPlaces: const <Place>[],
        searchQuery: '',
        selectedCategory: 'Tous',
        isLoading: true,
      );

  final List<Place> allPlaces;
  final String searchQuery;
  final String selectedCategory;
  final bool isLoading;
  final String? errorMessage;

  List<Place> get filteredPlaces {
    final lowerQuery = searchQuery.toLowerCase();
    return allPlaces.where((place) {
      final matchesQuery =
          lowerQuery.isEmpty ||
          place.name.toLowerCase().contains(lowerQuery) ||
          place.region.toLowerCase().contains(lowerQuery);
      final matchesCategory =
          selectedCategory == AppConfig.placeCategories.first ||
          place.category.toLowerCase() == selectedCategory.toLowerCase();
      return matchesQuery && matchesCategory;
    }).toList();
  }

  ExploreState copyWith({
    List<Place>? allPlaces,
    String? searchQuery,
    String? selectedCategory,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ExploreState(
      allPlaces: allPlaces ?? this.allPlaces,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}
