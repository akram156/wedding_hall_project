import 'package:flutter/material.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/listings/widgets/listings_catalog_view.dart';

/// Wedding Supplies catalog tab/screen with search, category filter, and empty state.
class SuppliesListingPage extends StatelessWidget {
  const SuppliesListingPage({
    super.key,
    this.listingsProvider,
    this.onListingTap,
    this.onBack,
    this.showBackButton = true,
    this.isFavourite,
    this.onFavouriteToggle,
  });

  final ListingsProvider? listingsProvider;
  final ValueChanged<ListingModel>? onListingTap;
  final VoidCallback? onBack;
  final bool showBackButton;
  final bool Function(ListingModel item)? isFavourite;
  final ValueChanged<ListingModel>? onFavouriteToggle;

  @override
  Widget build(BuildContext context) {
    return ListingsCatalogView(
      type: ListingType.supply,
      listingsProvider: listingsProvider,
      onListingTap: onListingTap,
      onBack: onBack,
      showBackButton: showBackButton,
      isFavourite: isFavourite,
      onFavouriteToggle: onFavouriteToggle,
    );
  }
}
