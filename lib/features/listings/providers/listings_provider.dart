import 'package:flutter/foundation.dart';
import 'package:wedding_hall_project/features/listings/models/listing_filter.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/repositories/listings_repository.dart';
import 'package:wedding_hall_project/features/listings/repositories/mock_listings_repository.dart';

/// State manager for Home featured carousels and Halls / Supplies catalog filtering.
class ListingsProvider extends ChangeNotifier {
  ListingsProvider({ListingsRepository? repository})
    : _repository = repository ?? MockListingsRepository();

  final ListingsRepository _repository;

  List<ListingModel> _featuredHalls = const [];
  List<ListingModel> _featuredSupplies = const [];
  List<ListingModel> _halls = const [];
  List<ListingModel> _supplies = const [];
  List<ListingModel> _providerHalls = const [];
  List<ListingModel> _providerSupplies = const [];

  String _hallsQuery = '';
  String _suppliesQuery = '';
  ListingFilter _hallsFilter = const ListingFilter();
  ListingFilter _suppliesFilter = const ListingFilter();

  bool _isLoadingHome = false;
  bool _isLoadingHalls = false;
  bool _isLoadingSupplies = false;
  bool _isLoadingProvider = false;
  String? _errorMessage;

  List<ListingModel> get featuredHalls => _featuredHalls;
  List<ListingModel> get featuredSupplies => _featuredSupplies;
  List<ListingModel> get halls => _halls;
  List<ListingModel> get supplies => _supplies;
  List<ListingModel> get providerHalls => _providerHalls;
  List<ListingModel> get providerSupplies => _providerSupplies;

  String get hallsQuery => _hallsQuery;
  String get suppliesQuery => _suppliesQuery;
  ListingFilter get hallsFilter => _hallsFilter;
  ListingFilter get suppliesFilter => _suppliesFilter;

  bool get isLoadingHome => _isLoadingHome;
  bool get isLoadingHalls => _isLoadingHalls;
  bool get isLoadingSupplies => _isLoadingSupplies;
  bool get isLoadingProvider => _isLoadingProvider;
  String? get errorMessage => _errorMessage;

  Future<void> loadFeatured() async {
    _isLoadingHome = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getFeaturedHalls(),
        _repository.getFeaturedSupplies(),
      ]);
      _featuredHalls = results[0];
      _featuredSupplies = results[1];
    } catch (_) {
      _errorMessage = 'auth.errors.generic';
    } finally {
      _isLoadingHome = false;
      notifyListeners();
    }
  }

  Future<void> loadHalls({String? query, ListingFilter? filter}) async {
    if (query != null) _hallsQuery = query;
    if (filter != null) _hallsFilter = filter;

    _isLoadingHalls = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _halls = await _repository.getHalls(
        query: _hallsQuery,
        filter: _hallsFilter,
      );
    } catch (_) {
      _errorMessage = 'auth.errors.generic';
    } finally {
      _isLoadingHalls = false;
      notifyListeners();
    }
  }

  Future<void> loadSupplies({String? query, ListingFilter? filter}) async {
    if (query != null) _suppliesQuery = query;
    if (filter != null) _suppliesFilter = filter;

    _isLoadingSupplies = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _supplies = await _repository.getSupplies(
        query: _suppliesQuery,
        filter: _suppliesFilter,
      );
    } catch (_) {
      _errorMessage = 'auth.errors.generic';
    } finally {
      _isLoadingSupplies = false;
      notifyListeners();
    }
  }

  Future<void> resetHallsFilters() async {
    _hallsQuery = '';
    _hallsFilter = const ListingFilter();
    await loadHalls();
  }

  Future<void> resetSuppliesFilters() async {
    _suppliesQuery = '';
    _suppliesFilter = const ListingFilter();
    await loadSupplies();
  }

  Future<void> loadProviderListings(String ownerId) async {
    _isLoadingProvider = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getProviderListings(ownerId, type: ListingType.hall),
        _repository.getProviderListings(ownerId, type: ListingType.supply),
      ]);
      _providerHalls = results[0];
      _providerSupplies = results[1];
    } catch (_) {
      _errorMessage = 'auth.errors.generic';
    } finally {
      _isLoadingProvider = false;
      notifyListeners();
    }
  }

  Future<ListingModel> createListing(ListingModel listing) async {
    final created = await _repository.createListing(listing);
    await _refreshAllAfterMutation(ownerId: created.ownerId);
    return created;
  }

  Future<ListingModel> updateListing(ListingModel listing) async {
    final updated = await _repository.updateListing(listing);
    await _refreshAllAfterMutation(ownerId: updated.ownerId);
    return updated;
  }

  Future<void> deleteListing(String id, {String? ownerId}) async {
    await _repository.deleteListing(id);
    await _refreshAllAfterMutation(ownerId: ownerId);
  }

  Future<void> _refreshAllAfterMutation({String? ownerId}) async {
    final futures = <Future<void>>[
      _repository.getFeaturedHalls().then((v) => _featuredHalls = v),
      _repository.getFeaturedSupplies().then((v) => _featuredSupplies = v),
      _repository
          .getHalls(query: _hallsQuery, filter: _hallsFilter)
          .then((v) => _halls = v),
      _repository
          .getSupplies(query: _suppliesQuery, filter: _suppliesFilter)
          .then((v) => _supplies = v),
    ];
    if (ownerId != null && ownerId.isNotEmpty) {
      futures.add(
        _repository
            .getProviderListings(ownerId, type: ListingType.hall)
            .then((v) => _providerHalls = v),
      );
      futures.add(
        _repository
            .getProviderListings(ownerId, type: ListingType.supply)
            .then((v) => _providerSupplies = v),
      );
    }
    await Future.wait(futures);
    notifyListeners();
  }
}
