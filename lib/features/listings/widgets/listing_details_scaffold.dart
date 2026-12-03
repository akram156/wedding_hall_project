import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/widgets/availability_calendar_widget.dart';
import 'package:wedding_hall_project/features/listings/widgets/listing_contact_bar.dart';
import 'package:wedding_hall_project/features/listings/widgets/listing_image_gallery.dart';
import 'package:wedding_hall_project/features/listings/widgets/listing_location_card.dart';
import 'package:wedding_hall_project/widgets/listing_card.dart';

/// Shared scaffold powering both [HallDetailsPage] and [SupplyDetailsPage].
class ListingDetailsScaffold extends StatelessWidget {
  const ListingDetailsScaffold({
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lang = context.locale.languageCode;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.72);
    final isHall = listing.type == ListingType.hall;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: ListingContactBar(
        phone: listing.phone,
        whatsapp: listing.whatsapp,
        onCallTap: onCallTap,
        onWhatsAppTap: onWhatsAppTap,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListingImageGallery(
              imageAssets: listing.imageAssets,
              memoryImages: listing.memoryImages,
              isFavourite: isFavourite,
              onBack: onBack,
              onFavouriteToggle: onFavouriteToggle,
            ),
            SafeArea(
              top: false,
              bottom: false,
              child: Padding(
                padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.localizedTitle(lang),
                    style: theme.textTheme.headlineSmall
                        ?.merge(AppTextStyles.detailsTitle)
                        .copyWith(color: colorScheme.primary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: AppSizes.iconSm,
                        color: colorScheme.secondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          listing.localizedAddress(lang),
                          style: theme.textTheme.bodySmall
                              ?.merge(AppTextStyles.caption)
                              .copyWith(color: mutedColor),
                        ),
                      ),
                    ],
                  ),
                  if (isHall && listing.guestCapacity != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          Icons.groups_outlined,
                          size: AppSizes.iconSm,
                          color: colorScheme.secondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'favourites.guestsCount'.tr(
                            namedArgs: {'count': '${listing.guestCapacity}'},
                          ),
                          style: theme.textTheme.bodySmall
                              ?.merge(AppTextStyles.caption)
                              .copyWith(color: mutedColor),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        ListingCard.formatPrice(listing.priceDz),
                        style: theme.textTheme.titleLarge
                            ?.merge(AppTextStyles.detailsTitle)
                            .copyWith(color: AppTheme.oliveGreen),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'common.dzCurrency'.tr(),
                        style: theme.textTheme.bodyMedium
                            ?.merge(AppTextStyles.sectionTitle)
                            .copyWith(color: AppTheme.oliveGreen),
                      ),
                    ],
                  ),
                  if (!isHall && listing.deliveryAvailable) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: AppSpacing.chipInsets,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: AppRadius.chip,
                        border: Border.all(
                          color: AppTheme.oliveGreen.withValues(alpha: 0.5),
                          width: AppSizes.borderThin,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_shipping_outlined,
                            size: AppSizes.iconSm,
                            color: AppTheme.oliveGreen,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'details.deliveryAvailable'.tr(),
                            style: theme.textTheme.bodySmall
                                ?.merge(AppTextStyles.caption)
                                .copyWith(
                                  color: AppTheme.oliveGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Divider(
                    color: colorScheme.outline,
                    thickness: AppSizes.borderThin,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    isHall
                        ? 'details.aboutHall'.tr()
                        : 'details.aboutSupply'.tr(),
                    style: theme.textTheme.titleMedium
                        ?.merge(AppTextStyles.sectionTitle)
                        .copyWith(color: colorScheme.primary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    listing.localizedDescription(lang),
                    style: theme.textTheme.bodyMedium
                        ?.merge(AppTextStyles.body)
                        .copyWith(color: mutedColor),
                  ),
                  if (isHall && listing.features.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: listing.features
                          .map(
                            (featureKey) => Container(
                              padding: AppSpacing.chipInsets,
                              decoration: BoxDecoration(
                                color: colorScheme.secondary.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: AppRadius.chip,
                              ),
                              child: Text(
                                'details.features.$featureKey'.tr(),
                                style: theme.textTheme.bodySmall
                                    ?.merge(AppTextStyles.caption)
                                    .copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Divider(
                    color: colorScheme.outline,
                    thickness: AppSizes.borderThin,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ListingLocationCard(
                    address: listing.localizedAddress(lang),
                    onOpenMap: onOpenMap,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Divider(
                    color: colorScheme.outline,
                    thickness: AppSizes.borderThin,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AvailabilityCalendarWidget(listing: listing),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }
}
