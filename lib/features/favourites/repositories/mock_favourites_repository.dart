import 'package:wedding_hall_project/features/favourites/repositories/favourites_repository.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';

/// In-memory favourites store using the same listing IDs as the catalog.
class MockFavouritesRepository implements FavouritesRepository {
  MockFavouritesRepository({List<ListingModel>? initialItems})
    : _items = List<ListingModel>.from(initialItems ?? defaultSeed);

  static const List<ListingModel> defaultSeed = [
    ListingModel(
      id: 'hall-royal-palace',
      type: ListingType.hall,
      titleEn: 'Royal Palace Hall',
      titleAr: 'قاعة القصر الملكي',
      wilayaEn: 'Algiers',
      wilayaAr: 'الجزائر',
      communeEn: 'Hydra',
      communeAr: 'حيدرة',
      addressEn: 'Route Hydra, Alger Centre',
      addressAr: 'طريق حيدرة، الجزائر الوسطى',
      priceDz: 120000,
      guestCapacity: 256,
      imageAssets: ['assets/images/sample_hall.png'],
      descriptionEn: 'An elegant setting for a wedding celebration.',
      descriptionAr: 'قاعة أنيقة للاحتفال بالزفاف.',
      phone: '0554616592',
      whatsapp: '213554616592',
      isFeatured: true,
    ),
    ListingModel(
      id: 'supply-flower-decoration',
      type: ListingType.supply,
      titleEn: 'Flower decoration',
      titleAr: 'تنسيق الزهور والديكور',
      wilayaEn: 'Algiers',
      wilayaAr: 'الجزائر',
      communeEn: 'Hydra',
      communeAr: 'حيدرة',
      addressEn: 'Rue Didouche Mourad, Algiers',
      addressAr: 'شارع ديدوش مراد، الجزائر',
      priceDz: 120000,
      imageAssets: ['assets/images/sample_flowers.png'],
      descriptionEn: 'Floral arrangements for your celebration.',
      descriptionAr: 'تنسيقات زهور لمناسبتكم.',
      phone: '0554616592',
      whatsapp: '213554616592',
      supplyCategory: SupplyCategory.decoration,
      deliveryAvailable: true,
      isFeatured: true,
    ),
    ListingModel(
      id: 'supply-wedding-dress',
      type: ListingType.supply,
      titleEn: 'Wedding dress',
      titleAr: 'فستان زفاف ملكي',
      wilayaEn: 'Algiers',
      wilayaAr: 'الجزائر',
      communeEn: 'Bab Ezzouar',
      communeAr: 'باب الزوار',
      addressEn: 'Centre Commercial, Bab Ezzouar, Algiers',
      addressAr: 'المركز التجاري، باب الزوار، الجزائر',
      priceDz: 120000,
      imageAssets: ['assets/images/sample_dress.png'],
      descriptionEn: 'Bridal gown rental with fitting included.',
      descriptionAr: 'كراء فستان زفاف مع جلسة قياس.',
      phone: '0662556677',
      whatsapp: '213662556677',
      supplyCategory: SupplyCategory.dresses,
      isFeatured: true,
    ),
  ];

  final List<ListingModel> _items;

  @override
  Future<List<ListingModel>> getFavourites() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<ListingModel>.unmodifiable(_items);
  }

  @override
  Future<bool> toggleFavourite(ListingModel item) async {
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
