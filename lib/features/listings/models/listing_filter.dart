import 'package:wedding_hall_project/features/listings/models/listing_model.dart';

/// Active filter criteria for Wedding Halls and Wedding Supplies listings.
class ListingFilter {
  const ListingFilter({
    this.wilayaEn,
    this.communeEn,
    this.minCapacity,
    this.category,
    this.availabilityDate,
    this.minPrice = defaultMinPrice,
    this.maxPrice = defaultMaxPrice,
  });

  static const double defaultMinPrice = 0;
  static const double defaultMaxPrice = 500000;

  final String? wilayaEn;
  final String? communeEn;
  final int? minCapacity;
  final SupplyCategory? category;
  final DateTime? availabilityDate;
  final double minPrice;
  final double maxPrice;

  bool get hasActiveFilters =>
      wilayaEn != null ||
      communeEn != null ||
      (minCapacity != null && minCapacity! > 0) ||
      category != null ||
      availabilityDate != null ||
      minPrice > defaultMinPrice ||
      maxPrice < defaultMaxPrice;

  int get activeFilterCount {
    var count = 0;
    if (wilayaEn != null) count++;
    if (communeEn != null) count++;
    if (minCapacity != null && minCapacity! > 0) count++;
    if (category != null) count++;
    if (availabilityDate != null) count++;
    if (minPrice > defaultMinPrice || maxPrice < defaultMaxPrice) count++;
    return count;
  }

  ListingFilter copyWith({
    String? wilayaEn,
    bool clearWilaya = false,
    String? communeEn,
    bool clearCommune = false,
    int? minCapacity,
    bool clearCapacity = false,
    SupplyCategory? category,
    bool clearCategory = false,
    DateTime? availabilityDate,
    bool clearDate = false,
    double? minPrice,
    double? maxPrice,
  }) {
    return ListingFilter(
      wilayaEn: clearWilaya ? null : (wilayaEn ?? this.wilayaEn),
      communeEn: clearCommune ? null : (communeEn ?? this.communeEn),
      minCapacity: clearCapacity ? null : (minCapacity ?? this.minCapacity),
      category: clearCategory ? null : (category ?? this.category),
      availabilityDate: clearDate
          ? null
          : (availabilityDate ?? this.availabilityDate),
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
    );
  }
}
