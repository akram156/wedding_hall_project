import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';

/// Shared horizontal listing card for Home, Halls, Supplies, Favourites, and My Listings.
///
/// Renders thumbnail, title, wilaya, guest capacity (halls) or category (supplies),
/// formatted olive-green price in DZ, and a 48x48 favourite heart toggle.
class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.listing,
    this.isFavourite = false,
    this.onFavouriteToggle,
    this.onEdit,
    this.onDelete,
    this.onTap,
  });

  final ListingModel listing;
  final bool isFavourite;
  final VoidCallback? onFavouriteToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  static String formatPrice(int price) {
    final text = price.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final reverseIndex = text.length - i;
      buffer.write(text[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lang = context.locale.languageCode;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.7);
    const priceColor = AppTheme.oliveGreen;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppRadius.card,
            border: Border.all(
              color: colorScheme.outline,
              width: AppSizes.borderThin,
            ),
            boxShadow: AppShadows.card,
          ),
          padding: AppSpacing.cardInsets,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: AppRadius.image,
                child: listing.memoryImages.isNotEmpty
                    ? Image.memory(
                        listing.memoryImages.first,
                        width: AppSizes.listCardImageWidth + AppSpacing.lg,
                        height: AppSizes.listCardImageHeight + AppSpacing.xl,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        listing.primaryImage,
                        width: AppSizes.listCardImageWidth + AppSpacing.lg,
                        height: AppSizes.listCardImageHeight + AppSpacing.xl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: AppSizes.listCardImageWidth + AppSpacing.lg,
                          height: AppSizes.listCardImageHeight + AppSpacing.xl,
                          color: colorScheme.surfaceContainerHighest,
                          alignment: Alignment.center,
                          child: Icon(
                            listing.type == ListingType.hall
                                ? Icons.storefront_rounded
                                : Icons.chair_rounded,
                            color: colorScheme.secondary,
                            size: AppSizes.iconLg,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.imageTextGap),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.listCardImageHeight + AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            listing.localizedTitle(lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium
                                ?.merge(AppTextStyles.listingName)
                                .copyWith(color: colorScheme.onSurface),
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
                                  listing.localizedWilaya(lang),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall
                                      ?.merge(AppTextStyles.caption)
                                      .copyWith(color: mutedColor),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              Icon(
                                listing.type == ListingType.hall
                                    ? Icons.groups_outlined
                                    : Icons.format_list_bulleted_rounded,
                                size: AppSizes.iconSm,
                                color: colorScheme.secondary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  listing.type == ListingType.hall
                                      ? 'favourites.guestsCount'.tr(
                                          namedArgs: {
                                            'count':
                                                '${listing.guestCapacity ?? 0}',
                                          },
                                        )
                                      : (listing.supplyCategory?.translationKey
                                                .tr() ??
                                            ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall
                                      ?.merge(AppTextStyles.caption)
                                      .copyWith(color: mutedColor),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Flexible(
                                  child: Text(
                                    formatPrice(listing.priceDz),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium
                                        ?.merge(AppTextStyles.price)
                                        .copyWith(color: priceColor),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  'common.dzCurrency'.tr(),
                                  style: theme.textTheme.labelSmall
                                      ?.merge(AppTextStyles.caption)
                                      .copyWith(
                                        color: priceColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (onEdit != null)
                            SizedBox(
                              width: AppSizes.fab - AppSpacing.sm,
                              height: AppSizes.fab - AppSpacing.sm,
                              child: IconButton(
                                onPressed: onEdit,
                                tooltip: 'myListings.editTooltip'.tr(),
                                icon: Icon(
                                  Icons.edit_outlined,
                                  color: colorScheme.primary,
                                  size: AppSizes.iconMd,
                                ),
                              ),
                            ),
                          if (onDelete != null)
                            SizedBox(
                              width: AppSizes.fab - AppSpacing.sm,
                              height: AppSizes.fab - AppSpacing.sm,
                              child: IconButton(
                                onPressed: onDelete,
                                tooltip: 'myListings.deleteTooltip'.tr(),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: colorScheme.error,
                                  size: AppSizes.iconMd,
                                ),
                              ),
                            ),
                          if (onEdit == null && onDelete == null)
                            SizedBox(
                              width: AppSizes.fab - AppSpacing.sm,
                              height: AppSizes.fab - AppSpacing.sm,
                              child: IconButton(
                                onPressed: onFavouriteToggle,
                                tooltip: isFavourite
                                    ? 'favourites.removeFavouriteTooltip'.tr()
                                    : 'listings.favouriteTooltip'.tr(),
                                icon: Icon(
                                  isFavourite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: colorScheme.secondary,
                                  size: AppSizes.iconMd,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
