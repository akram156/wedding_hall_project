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

  String _hallsQuery = '';
  String _suppliesQuery = '';
  ListingFilter _hallsFilter = const ListingFilter();
  ListingFilter _suppliesFilter = const ListingFilter();

  bool _isLoadingHome = false;
  bool _isLoadingHalls = false;
  bool _isLoadingSupplies = false;
  String? _errorMessage;

  List<ListingModel> get featuredHalls => _featuredHalls;
  List<ListingModel> get featuredSupplies => _featuredSupplies;
  List<ListingModel> get halls => _halls;
  List<ListingModel> get supplies => _supplies;

  String get hallsQuery => _hallsQuery;
  String get suppliesQuery => _suppliesQuery;
  ListingFilter get hallsFilter => _hallsFilter;
  ListingFilter get suppliesFilter => _suppliesFilter;

  bool get isLoadingHome => _isLoadingHome;
  bool get isLoadingHalls => _isLoadingHalls;
  bool get isLoadingSupplies => _isLoadingSupplies;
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
}
