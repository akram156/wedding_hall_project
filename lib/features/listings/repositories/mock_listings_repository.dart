import 'package:wedding_hall_project/features/listings/models/listing_filter.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/repositories/listings_repository.dart';

/// In-memory MVP implementation of [ListingsRepository] seeded with Algerian wedding data.
class MockListingsRepository implements ListingsRepository {
  MockListingsRepository({
    this.latency = const Duration(milliseconds: 220),
    List<ListingModel>? seedListings,
  }) : _listings = List<ListingModel>.from(seedListings ?? _defaultListings);

  final Duration latency;
  final List<ListingModel> _listings;

  Future<void> _simulateLatency() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
  }

  @override
  Future<List<ListingModel>> getFeaturedHalls() async {
    await _simulateLatency();
    return _listings
        .where((item) => item.type == ListingType.hall && item.isFeatured)
        .toList(growable: false);
  }

  @override
  Future<List<ListingModel>> getFeaturedSupplies() async {
    await _simulateLatency();
    return _listings
        .where((item) => item.type == ListingType.supply && item.isFeatured)
        .toList(growable: false);
  }

  @override
  Future<List<ListingModel>> getHalls({
    String? query,
    ListingFilter? filter,
  }) async {
    await _simulateLatency();
    return _filterListings(
      type: ListingType.hall,
      query: query,
      filter: filter,
    );
  }

  @override
  Future<List<ListingModel>> getSupplies({
    String? query,
    ListingFilter? filter,
  }) async {
    await _simulateLatency();
    return _filterListings(
      type: ListingType.supply,
      query: query,
      filter: filter,
    );
  }

  @override
  Future<ListingModel?> getListingById(String id) async {
    await _simulateLatency();
    for (final item in _listings) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<ListingModel>> getProviderListings(
    String ownerId, {
    ListingType? type,
  }) async {
    await _simulateLatency();
    return _listings
        .where(
          (item) =>
              item.ownerId == ownerId && (type == null || item.type == type),
        )
        .toList(growable: false);
  }

  @override
  Future<ListingModel> createListing(ListingModel listing) async {
    await _simulateLatency();
    _listings.insert(0, listing);
    return listing;
  }

  @override
  Future<ListingModel> updateListing(ListingModel listing) async {
    await _simulateLatency();
    final index = _listings.indexWhere((item) => item.id == listing.id);
    if (index != -1) {
      _listings[index] = listing;
    } else {
      _listings.insert(0, listing);
    }
    return listing;
  }

  @override
  Future<void> deleteListing(String id) async {
    await _simulateLatency();
    _listings.removeWhere((item) => item.id == id);
  }

  List<ListingModel> _filterListings({
    required ListingType type,
    String? query,
    ListingFilter? filter,
  }) {
    final normalizedQuery = query?.trim().toLowerCase() ?? '';
    return _listings
        .where((item) {
          if (item.type != type) return false;

          if (normalizedQuery.isNotEmpty) {
            final matchesTitle =
                item.titleEn.toLowerCase().contains(normalizedQuery) ||
                item.titleAr.toLowerCase().contains(normalizedQuery);
            final matchesLocation =
                item.wilayaEn.toLowerCase().contains(normalizedQuery) ||
                item.wilayaAr.toLowerCase().contains(normalizedQuery) ||
                item.communeEn.toLowerCase().contains(normalizedQuery) ||
                item.communeAr.toLowerCase().contains(normalizedQuery);
            if (!matchesTitle && !matchesLocation) return false;
          }

          if (filter != null) {
            if (filter.wilayaEn != null && item.wilayaEn != filter.wilayaEn) {
              return false;
            }
            if (filter.communeEn != null &&
                item.communeEn != filter.communeEn) {
              return false;
            }
            if (filter.minCapacity != null && filter.minCapacity! > 0) {
              if ((item.guestCapacity ?? 0) < filter.minCapacity!) return false;
            }
            if (filter.category != null &&
                item.supplyCategory != filter.category) {
              return false;
            }
            if (filter.availabilityDate != null &&
                item.isDateBooked(filter.availabilityDate!)) {
              return false;
            }
            if (item.priceDz < filter.minPrice ||
                item.priceDz > filter.maxPrice) {
              return false;
            }
          }

          return true;
        })
        .toList(growable: false);
  }

  static final List<ListingModel> _defaultListings = [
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
      imageAssets: const [
        'assets/images/sample_hall.png',
        'assets/images/sample_flowers.png',
      ],
      descriptionEn:
          'An elegant setting for your celebration, with a spacious reception hall, warm lighting and room for 256 guests.',
      descriptionAr:
          'قاعة فاخرة لحفل زفافك، تضم صالة استقبال واسعة وإضاءة دافئة وتتسع لـ 256 ضيفاً.',
      features: const ['kitchen', 'separateRooms', 'parking', 'airConditioner'],
      bookedDates: [
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 9),
        DateTime(2026, 12, 10),
        DateTime(2026, 12, 16),
      ],
      availableDates: [
        DateTime(2026, 12, 13),
        DateTime(2026, 12, 14),
        DateTime(2026, 12, 21),
        DateTime(2026, 12, 22),
      ],
      phone: '0554616592',
      whatsapp: '213554616592',
      isFeatured: true,
      ownerId: 'provider_001',
    ),
    ListingModel(
      id: 'hall-palace-fetes',
      type: ListingType.hall,
      titleEn: 'Palace des fetes',
      titleAr: 'قصر الأفراح الشراقة',
      wilayaEn: 'Algiers',
      wilayaAr: 'الجزائر',
      communeEn: 'Chéraga',
      communeAr: 'الشراقة',
      addressEn: 'Route Ouled Fayet, vers Chéraga, Cheraga',
      addressAr: 'طريق أولاد فايت، باتجاه الشراقة، الشراقة',
      priceDz: 120000,
      guestCapacity: 300,
      imageAssets: const [
        'assets/images/sample_hall.png',
        'assets/images/sample_flowers.png',
      ],
      descriptionEn:
          'An elegant setting for your celebration, with a spacious reception hall, warm lighting and room for 300 guests.',
      descriptionAr:
          'مكان أنيق لاحتفالك، مع قاعة استقبال فسيحة وإضاءة دافئة ومرافق متكاملة لـ 300 ضيف.',
      features: const ['kitchen', 'separateRooms', 'parking', 'airConditioner'],
      bookedDates: [
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 9),
        DateTime(2026, 12, 10),
      ],
      availableDates: [
        DateTime(2026, 12, 13),
        DateTime(2026, 12, 14),
        DateTime(2026, 12, 21),
      ],
      phone: '0550112233',
      whatsapp: '213550112233',
      isFeatured: true,
      ownerId: 'provider_001',
    ),
    ListingModel(
      id: 'hall-oran-el-bahia',
      type: ListingType.hall,
      titleEn: 'El Bahia Grand Hall',
      titleAr: 'قاعة الباهية الكبرى',
      wilayaEn: 'Oran',
      wilayaAr: 'وهران',
      communeEn: 'Bir El Djir',
      communeAr: 'بئر الجير',
      addressEn: 'Boulevard Millenium, Bir El Djir, Oran',
      addressAr: 'شارع الألفية، بئر الجير، وهران',
      priceDz: 180000,
      guestCapacity: 400,
      imageAssets: const ['assets/images/sample_hall.png'],
      descriptionEn:
          'Modern crystal chandelier venue in Oran with private bridal suite and valet parking.',
      descriptionAr:
          'قاعة عصرية في وهران بثريات فاخرة وجناح خاص للعروس وموقف سيارات.',
      features: const ['separateRooms', 'parking', 'airConditioner'],
      bookedDates: [DateTime(2026, 12, 11), DateTime(2026, 12, 12)],
      availableDates: [DateTime(2026, 12, 18), DateTime(2026, 12, 19)],
      phone: '0661223344',
      whatsapp: '213661223344',
      isFeatured: true,
    ),
    ListingModel(
      id: 'hall-constantine-cirta',
      type: ListingType.hall,
      titleEn: 'Cirta Velvet Venue',
      titleAr: 'قاعة سيرتا المخملية',
      wilayaEn: 'Constantine',
      wilayaAr: 'قسنطينة',
      communeEn: 'El Khroub',
      communeAr: 'الخروب',
      addressEn: 'Zone d’activité, El Khroub, Constantine',
      addressAr: 'منطقة النشاطات، الخروب، قسنطينة',
      priceDz: 95000,
      guestCapacity: 180,
      imageAssets: const ['assets/images/sample_hall.png'],
      descriptionEn:
          'Warm intimate wedding hall designed for traditional Constantine celebrations.',
      descriptionAr:
          'قاعة أفراح دافئة مصممة خصيصاً للأعراس القسنطينية التقليدية.',
      features: const ['kitchen', 'separateRooms'],
      bookedDates: [DateTime(2026, 12, 5)],
      availableDates: [DateTime(2026, 12, 15), DateTime(2026, 12, 20)],
      phone: '0770334455',
      whatsapp: '213770334455',
    ),
    ListingModel(
      id: 'hall-blida-atlas',
      type: ListingType.hall,
      titleEn: 'Atlas Rose Garden Hall',
      titleAr: 'قاعة حدائق الأطلس',
      wilayaEn: 'Blida',
      wilayaAr: 'البليدة',
      communeEn: 'Boufarik',
      communeAr: 'بوفاريك',
      addressEn: 'Route Nationale 1, Boufarik, Blida',
      addressAr: 'الطريق الوطني رقم 1، بوفاريك، البليدة',
      priceDz: 145000,
      guestCapacity: 220,
      imageAssets: const ['assets/images/sample_hall.png'],
      descriptionEn:
          'Indoor-outdoor garden reception hall surrounded by orange groves in Blida.',
      descriptionAr:
          'قاعة استقبال داخلية وخارجية محاطة ببساتين البرتقال في البليدة.',
      features: const ['parking', 'kitchen', 'airConditioner'],
      bookedDates: [DateTime(2026, 12, 19)],
      availableDates: [DateTime(2026, 12, 26), DateTime(2026, 12, 27)],
      phone: '0551445566',
      whatsapp: '213551445566',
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
      supplyCategory: SupplyCategory.decoration,
      deliveryAvailable: true,
      imageAssets: const [
        'assets/images/sample_flowers.png',
        'assets/images/sample_hall.png',
      ],
      descriptionEn:
          'Bespoke burgundy and ivory floral arches, centerpieces, and stage styling tailored to your venue.',
      descriptionAr:
          'تنسيق زهور مخصص بألوان العنابي والعاجي لتزيين المنصة وطاولات الضيوف.',
      bookedDates: [DateTime(2026, 12, 10)],
      availableDates: [DateTime(2026, 12, 13), DateTime(2026, 12, 14)],
      phone: '0554616592',
      whatsapp: '213554616592',
      isFeatured: true,
      ownerId: 'provider_001',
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
      supplyCategory: SupplyCategory.dresses,
      deliveryAvailable: false,
      imageAssets: const ['assets/images/sample_dress.png'],
      descriptionEn:
          'Hand-embroidered bridal gown rental with veil and custom fitting session included.',
      descriptionAr:
          'كراء فستان زفاف مطرز يدوياً مع الطرحة وجلسة قياس وتعديل مجانية.',
      bookedDates: [DateTime(2026, 12, 9)],
      availableDates: [DateTime(2026, 12, 15), DateTime(2026, 12, 21)],
      phone: '0662556677',
      whatsapp: '213662556677',
      isFeatured: true,
    ),
    ListingModel(
      id: 'supply-bmw-burgundy',
      type: ListingType.supply,
      titleEn: 'BMW burgundy',
      titleAr: 'بي إم دبليو عنابية',
      wilayaEn: 'Algiers',
      wilayaAr: 'الجزائر',
      communeEn: 'Chéraga',
      communeAr: 'الشراقة',
      addressEn: 'Route Ouled Fayet, vers Chéraga, Cheraga',
      addressAr: 'طريق أولاد فايت، باتجاه الشراقة، الشراقة',
      priceDz: 120000,
      supplyCategory: SupplyCategory.cars,
      deliveryAvailable: true,
      imageAssets: const [
        'assets/images/supply-bmw-burgundy.png',
        'assets/images/sample_hall.png',
      ],
      descriptionEn:
          'An elegant brand new car to take your bride in an unforgettable trip.',
      descriptionAr: 'سيارة جديدة وأنيقة لترافق عروسك في رحلة لا تنسى.',
      bookedDates: [
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 9),
        DateTime(2026, 12, 10),
      ],
      availableDates: [
        DateTime(2026, 12, 13),
        DateTime(2026, 12, 14),
        DateTime(2026, 12, 21),
      ],
      phone: '0771667788',
      whatsapp: '213771667788',
      isFeatured: true,
      ownerId: 'provider_001',
    ),
    ListingModel(
      id: 'supply-ambient-lighting',
      type: ListingType.supply,
      titleEn: 'Crystal Chandelier Lighting',
      titleAr: 'إضاءة ثريات الكريستال',
      wilayaEn: 'Sétif',
      wilayaAr: 'سطيف',
      communeEn: 'El Eulma',
      communeAr: 'العلمة',
      addressEn: 'Avenue de l’ALN, El Eulma, Sétif',
      addressAr: 'شارع جيش التحرير الوطني، العلمة، سطيف',
      priceDz: 65000,
      supplyCategory: SupplyCategory.lighting,
      deliveryAvailable: true,
      imageAssets: const ['assets/images/sample_hall.png'],
      descriptionEn:
          'Warm LED spotlights, fairy light canopies, and sound-reactive dancefloor lighting.',
      descriptionAr:
          'إضاءة احترافية دافئة وستائر ضوئية لإبراز جمال قاعة الزفاف.',
      bookedDates: [DateTime(2026, 12, 12)],
      availableDates: [DateTime(2026, 12, 17), DateTime(2026, 12, 24)],
      phone: '0553778899',
      whatsapp: '213553778899',
    ),
    ListingModel(
      id: 'supply-royal-catering',
      type: ListingType.supply,
      titleEn: 'Traditional Algerian Catering',
      titleAr: 'ضيافة الأعراس التقليدية',
      wilayaEn: 'Oran',
      wilayaAr: 'وهران',
      communeEn: 'Es Sénia',
      communeAr: 'السانية',
      addressEn: 'Quartier El Qods, Es Sénia, Oran',
      addressAr: 'حي القدس، السانية، وهران',
      priceDz: 250000,
      supplyCategory: SupplyCategory.catering,
      deliveryAvailable: true,
      imageAssets: const ['assets/images/sample_flowers.png'],
      descriptionEn:
          'Full-service wedding dinner, traditional pastries, and mint tea service for up to 300 guests.',
      descriptionAr:
          'خدمة عشاء زفاف متكاملة مع الحلويات التقليدية والشاي لغاية 300 ضيف.',
      bookedDates: [DateTime(2026, 12, 18)],
      availableDates: [DateTime(2026, 12, 25), DateTime(2026, 12, 26)],
      phone: '0663889900',
      whatsapp: '213663889900',
    ),
  ];
}
