// TEMP: Placeholder listing model until Mohamed merges HallModel and SupplyModel.
// Replace this class and [TempListingCard] during Day 5 integration.

/// Listing type used to filter favourites across All, Halls, and Supplies.
enum FavouriteListingType { hall, supply }

/// Temporary listing data model matching the fields rendered in Figma's listing card.
class TempListingItem {
  const TempListingItem({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.wilayaEn,
    required this.wilayaAr,
    required this.type,
    required this.priceDz,
    required this.imageAsset,
    this.guestCount,
    this.supplyCategoryEn,
    this.supplyCategoryAr,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String wilayaEn;
  final String wilayaAr;
  final FavouriteListingType type;
  final int priceDz;
  final String imageAsset;
  final int? guestCount;
  final String? supplyCategoryEn;
  final String? supplyCategoryAr;

  /// Returns localized title for the current [languageCode].
  String localizedTitle(String languageCode) =>
      languageCode == 'ar' ? titleAr : titleEn;

  /// Returns localized wilaya name for the current [languageCode].
  String localizedWilaya(String languageCode) =>
      languageCode == 'ar' ? wilayaAr : wilayaEn;

  /// Returns localized supply category label for the current [languageCode].
  String? localizedSupplyCategory(String languageCode) =>
      languageCode == 'ar' ? supplyCategoryAr : supplyCategoryEn;
}
