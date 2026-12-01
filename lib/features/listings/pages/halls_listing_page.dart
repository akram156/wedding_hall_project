import 'package:flutter/material.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/listings/widgets/listings_catalog_view.dart';

/// Wedding Halls catalog tab/screen with search, filter sheet, and empty state.
class HallsListingPage extends StatelessWidget {
  const HallsListingPage({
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
      type: ListingType.hall,
      listingsProvider: listingsProvider,
      onListingTap: onListingTap,
      onBack: onBack,
      showBackButton: showBackButton,
      isFavourite: isFavourite,
      onFavouriteToggle: onFavouriteToggle,
    );
  }
}
