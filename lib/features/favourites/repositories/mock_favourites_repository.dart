import 'package:wedding_hall_project/features/favourites/models/temp_listing_item.dart';
import 'package:wedding_hall_project/features/favourites/repositories/favourites_repository.dart';

/// In-memory mock implementation of [FavouritesRepository] seeded with Algerian wedding listings.
class MockFavouritesRepository implements FavouritesRepository {
  MockFavouritesRepository({List<TempListingItem>? initialItems})
    : _items = List<TempListingItem>.from(initialItems ?? defaultSeed);

  /// Realistic Algerian seed data matching the Figma favourites frame.
  static const List<TempListingItem> defaultSeed = [
    TempListingItem(
      id: 'hall_001',
      titleEn: 'Royal Palace Hall',
      titleAr: 'قاعة القصر الملكي',
      wilayaEn: 'Algiers',
      wilayaAr: 'الجزائر',
      type: FavouriteListingType.hall,
      guestCount: 256,
      priceDz: 120000,
      imageAsset: 'assets/images/sample_hall.png',
    ),
    TempListingItem(
      id: 'supply_001',
      titleEn: 'Flower decoration',
      titleAr: 'تنسيق الزهور والديكور',
      wilayaEn: 'Oran',
      wilayaAr: 'وهران',
      type: FavouriteListingType.supply,
      supplyCategoryEn: 'Decoration',
      supplyCategoryAr: 'ديكور',
      priceDz: 120000,
      imageAsset: 'assets/images/sample_flowers.png',
    ),
    TempListingItem(
      id: 'supply_002',
      titleEn: 'Wedding dress',
      titleAr: 'فستان زفاف فاخر',
      wilayaEn: 'Constantine',
      wilayaAr: 'قسنطينة',
      type: FavouriteListingType.supply,
      supplyCategoryEn: 'Bridal wear',
      supplyCategoryAr: 'فساتين الأعراس',
      priceDz: 120000,
      imageAsset: 'assets/images/sample_dress.png',
    ),
  ];

  final List<TempListingItem> _items;

  @override
  Future<List<TempListingItem>> getFavourites() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<TempListingItem>.unmodifiable(_items);
  }

  @override
  Future<bool> toggleFavourite(TempListingItem item) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final index = _items.indexWhere((element) => element.id == item.id);
    if (index >= 0) {
      _items.removeAt(index);
      return false;
    }
    _items.insert(0, item);
    return true;
  }

  @override
  Future<void> removeFavourite(String listingId) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _items.removeWhere((element) => element.id == listingId);
  }
}
