import 'package:flutter/material.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/widgets/listing_details_scaffold.dart';

/// Detail screen for a Wedding Supply listing.
class SupplyDetailsPage extends StatelessWidget {
  const SupplyDetailsPage({
    super.key,
    required this.listing,
    this.isFavourite = false,
    this.onFavouriteToggle,
    this.onBack,
    this.onOpenMap,
    this.onCallTap,
    this.onWhatsAppTap,
  });

  final ListingModel listing;
  final bool isFavourite;
  final VoidCallback? onFavouriteToggle;
  final VoidCallback? onBack;
  final VoidCallback? onOpenMap;
  final VoidCallback? onCallTap;
  final VoidCallback? onWhatsAppTap;

  @override
  Widget build(BuildContext context) {
    return ListingDetailsScaffold(
      listing: listing,
      isFavourite: isFavourite,
      onFavouriteToggle: onFavouriteToggle,
      onBack: onBack,
      onOpenMap: onOpenMap,
      onCallTap: onCallTap,
      onWhatsAppTap: onWhatsAppTap,
    );
  }
}
