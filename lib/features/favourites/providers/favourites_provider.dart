import 'package:flutter/foundation.dart';
import 'package:wedding_hall_project/features/favourites/repositories/favourites_repository.dart';
import 'package:wedding_hall_project/features/favourites/repositories/mock_favourites_repository.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';

/// Filter options shown in the My Favourites segmented control.
enum FavouriteFilterTab { all, halls, supplies }

/// Manages saved favourites list, active segmented tab, and live counts.
class FavouritesProvider extends ChangeNotifier {
  FavouritesProvider({
    FavouritesRepository? repository,
    bool loadImmediately = true,
  }) : _repository = repository ?? MockFavouritesRepository() {
    if (loadImmediately) {
      loadFavourites();
    }
  }

  final FavouritesRepository _repository;

  List<ListingModel> _items = const [];
  FavouriteFilterTab _selectedTab = FavouriteFilterTab.all;
  bool _isLoading = false;

  /// All saved items across halls and supplies.
  List<ListingModel> get items => _items;

  bool isFavourite(ListingModel item) =>
      _items.any((favourite) => favourite.id == item.id);

  /// Currently selected category filter tab.
  FavouriteFilterTab get selectedTab => _selectedTab;

  /// True while fetching initial favourites.
  bool get isLoading => _isLoading;

  /// Total count of all saved favourites.
  int get allCount => _items.length;

  /// Count of saved halls.
  int get hallsCount =>
      _items.where((item) => item.type == ListingType.hall).length;

  /// Count of saved supplies.
  int get suppliesCount =>
      _items.where((item) => item.type == ListingType.supply).length;

  /// Items filtered by [_selectedTab].
  List<ListingModel> get filteredItems {
    switch (_selectedTab) {
      case FavouriteFilterTab.all:
        return _items;
      case FavouriteFilterTab.halls:
        return _items
            .where((item) => item.type == ListingType.hall)
            .toList(growable: false);
      case FavouriteFilterTab.supplies:
        return _items
            .where((item) => item.type == ListingType.supply)
            .toList(growable: false);
    }
  }

  /// Loads favourites from the repository.
  Future<void> loadFavourites() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _repository.getFavourites();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Changes the active segmented filter tab.
  void selectTab(FavouriteFilterTab tab) {
    if (_selectedTab != tab) {
      _selectedTab = tab;
      notifyListeners();
    }
  }

  /// Removes [item] immediately (optimistic update) and syncs with repository.
  Future<void> removeFavourite(ListingModel item) async {
    _items = _items.where((e) => e.id != item.id).toList(growable: false);
    notifyListeners();
    await _repository.removeFavourite(item.id);
  }

  /// Toggles favourite state for [item].
  Future<bool> toggleFavourite(ListingModel item) async {
    final exists = _items.any((e) => e.id == item.id);
    if (exists) {
      await removeFavourite(item);
      return false;
    }
    _items = [item, ..._items];
    notifyListeners();
    return _repository.toggleFavourite(item);
  }
}
