import 'package:wedding_hall_project/features/listings/models/listing_filter.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';

/// Repository contract for browsing, searching, and filtering Afrah listings.
abstract class ListingsRepository {
  Future<List<ListingModel>> getFeaturedHalls();

  Future<List<ListingModel>> getFeaturedSupplies();

  Future<List<ListingModel>> getHalls({String? query, ListingFilter? filter});

  Future<List<ListingModel>> getSupplies({
    String? query,
    ListingFilter? filter,
  });

  Future<ListingModel?> getListingById(String id);
}
