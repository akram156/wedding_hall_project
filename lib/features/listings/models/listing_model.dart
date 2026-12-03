import 'dart:typed_data';

/// Type of marketplace listing in Afrah.
enum ListingType { hall, supply }

/// Supply categories supported by the catalog and filter sheet.
enum SupplyCategory {
  decoration,
  dresses,
  cars,
  lighting,
  catering;

  String get translationKey => 'listings.categories.$name';
}

/// Shared marketplace listing model covering both Wedding Halls and Wedding Supplies.
///
/// Designed to replace `TempListingItem` during integration while keeping all
/// card and detail fields unified for Home, Halls, Supplies, Favourites, and My Listings.
class ListingModel {
  const ListingModel({
    required this.id,
    required this.type,
    required this.titleEn,
    required this.titleAr,
    required this.wilayaEn,
    required this.wilayaAr,
    required this.communeEn,
    required this.communeAr,
    required this.addressEn,
    required this.addressAr,
    required this.priceDz,
    required this.imageAssets,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.phone,
    required this.whatsapp,
    this.guestCapacity,
    this.supplyCategory,
    this.deliveryAvailable = false,
    this.features = const [],
    this.bookedDates = const [],
    this.availableDates = const [],
    this.isFeatured = false,
    this.ownerId,
    this.memoryImages = const [],
  });

  final String id;
  final ListingType type;
  final String titleEn;
  final String titleAr;
  final String wilayaEn;
  final String wilayaAr;
  final String communeEn;
  final String communeAr;
  final String addressEn;
  final String addressAr;
  final int priceDz;
  final List<String> imageAssets;
  final String descriptionEn;
  final String descriptionAr;
  final String phone;
  final String whatsapp;
  final int? guestCapacity;
  final SupplyCategory? supplyCategory;
  final bool deliveryAvailable;

  /// Feature translation keys under `details.features.*` (e.g. `kitchen`, `parking`).
  final List<String> features;
  final List<DateTime> bookedDates;
  final List<DateTime> availableDates;
  final bool isFeatured;
  final String? ownerId;
  final List<Uint8List> memoryImages;

  String get primaryImage => imageAssets.isNotEmpty
      ? imageAssets.first
      : 'assets/images/sample_hall.png';

  String localizedTitle(String languageCode) =>
      languageCode == 'ar' ? titleAr : titleEn;

  String localizedWilaya(String languageCode) =>
      languageCode == 'ar' ? wilayaAr : wilayaEn;

  String localizedCommune(String languageCode) =>
      languageCode == 'ar' ? communeAr : communeEn;

  String localizedAddress(String languageCode) =>
      languageCode == 'ar' ? addressAr : addressEn;

  String localizedDescription(String languageCode) =>
      languageCode == 'ar' ? descriptionAr : descriptionEn;

  bool isDateBooked(DateTime day) => bookedDates.any(
    (d) => d.year == day.year && d.month == day.month && d.day == day.day,
  );

  bool isDateAvailable(DateTime day) => availableDates.any(
    (d) => d.year == day.year && d.month == day.month && d.day == day.day,
  );

  ListingModel copyWith({
    String? id,
    ListingType? type,
    String? titleEn,
    String? titleAr,
    String? wilayaEn,
    String? wilayaAr,
    String? communeEn,
    String? communeAr,
    String? addressEn,
    String? addressAr,
    int? priceDz,
    List<String>? imageAssets,
    String? descriptionEn,
    String? descriptionAr,
    String? phone,
    String? whatsapp,
    int? guestCapacity,
    SupplyCategory? supplyCategory,
    bool? deliveryAvailable,
    List<String>? features,
    List<DateTime>? bookedDates,
    List<DateTime>? availableDates,
    bool? isFeatured,
    String? ownerId,
    List<Uint8List>? memoryImages,
  }) {
    return ListingModel(
      id: id ?? this.id,
      type: type ?? this.type,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      wilayaEn: wilayaEn ?? this.wilayaEn,
      wilayaAr: wilayaAr ?? this.wilayaAr,
      communeEn: communeEn ?? this.communeEn,
      communeAr: communeAr ?? this.communeAr,
      addressEn: addressEn ?? this.addressEn,
      addressAr: addressAr ?? this.addressAr,
      priceDz: priceDz ?? this.priceDz,
      imageAssets: imageAssets ?? this.imageAssets,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      guestCapacity: guestCapacity ?? this.guestCapacity,
      supplyCategory: supplyCategory ?? this.supplyCategory,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
      features: features ?? this.features,
      bookedDates: bookedDates ?? this.bookedDates,
      availableDates: availableDates ?? this.availableDates,
      isFeatured: isFeatured ?? this.isFeatured,
      ownerId: ownerId ?? this.ownerId,
      memoryImages: memoryImages ?? this.memoryImages,
    );
  }
}
