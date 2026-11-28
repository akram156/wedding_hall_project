import 'package:wedding_hall_project/features/favourites/models/temp_listing_item.dart';

/// Contract for reading and toggling the user's saved favourite listings.
///
/// Swap [MockFavouritesRepository] for a Firestore/local persistence implementation
/// without changing the UI.
abstract class FavouritesRepository {
  /// Returns the current list of favourite listings.
  Future<List<TempListingItem>> getFavourites();

  /// Toggles favourite state for [item]. Returns `true` if added, `false` if removed.
  Future<bool> toggleFavourite(TempListingItem item);

  /// Removes the listing matching [listingId] from favourites.
  Future<void> removeFavourite(String listingId);
}
