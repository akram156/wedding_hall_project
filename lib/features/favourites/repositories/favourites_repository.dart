import 'package:wedding_hall_project/features/listings/models/listing_model.dart';

/// Contract for reading and toggling the user's saved listings.
abstract class FavouritesRepository {
  Future<List<ListingModel>> getFavourites();

  Future<bool> toggleFavourite(ListingModel item);

  Future<void> removeFavourite(String listingId);
}
