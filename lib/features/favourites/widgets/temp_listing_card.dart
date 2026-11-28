import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/features/favourites/models/temp_listing_item.dart';

// TEMP: Placeholder widget matching Mohamed's ListingCard design in Figma.
// Swap this widget for `ListingCard` once `lib/widgets/listing_card.dart` is merged.

/// Temporary listing card rendered in [FavouritePage] until shared `ListingCard` lands.
class TempListingCard extends StatelessWidget {
  const TempListingCard({
    super.key,
    required this.item,
    required this.onRemoveFavourite,
    this.onTap,
  });

  final TempListingItem item;
  final VoidCallback onRemoveFavourite;
  final VoidCallback? onTap;

  String _formatPrice(int price) {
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
    final priceColor = AppTheme.oliveGreen;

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
                child: Image.asset(
                  item.imageAsset,
                  width: AppSizes.listCardImageWidth + AppSpacing.lg,
                  height: AppSizes.listCardImageHeight + AppSpacing.xl,
                  fit: BoxFit.cover,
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
                            item.localizedTitle(lang),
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
                                  item.localizedWilaya(lang),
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
                                item.type == FavouriteListingType.hall
                                    ? Icons.groups_outlined
                                    : Icons.format_list_bulleted_rounded,
                                size: AppSizes.iconSm,
                                color: colorScheme.secondary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  item.type == FavouriteListingType.hall
                                      ? 'favourites.guestsCount'.tr(
                                          namedArgs: {
                                            'count': '${item.guestCount ?? 0}',
                                          },
                                        )
                                      : (item.localizedSupplyCategory(lang) ??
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
                                    _formatPrice(item.priceDz),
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
                          IconButton(
                            onPressed: onRemoveFavourite,
                            tooltip: 'favourites.removeFavouriteTooltip'.tr(),
                            icon: Icon(
                              Icons.favorite_rounded,
                              color: colorScheme.secondary,
                              size: AppSizes.iconMd,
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
