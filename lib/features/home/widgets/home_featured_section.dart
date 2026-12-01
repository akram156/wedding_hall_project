import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/widgets/listing_card.dart';

/// Horizontal featured carousel with section header, "see all" link, and page dots.
class HomeFeaturedSection extends StatefulWidget {
  const HomeFeaturedSection({
    super.key,
    required this.title,
    required this.items,
    this.onSeeAll,
    this.onListingTap,
    this.isFavourite,
    this.onFavouriteToggle,
  });

  final String title;
  final List<ListingModel> items;
  final VoidCallback? onSeeAll;
  final ValueChanged<ListingModel>? onListingTap;
  final bool Function(ListingModel item)? isFavourite;
  final ValueChanged<ListingModel>? onFavouriteToggle;

  @override
  State<HomeFeaturedSection> createState() => _HomeFeaturedSectionState();
}

class _HomeFeaturedSectionState extends State<HomeFeaturedSection> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium
                    ?.merge(AppTextStyles.sectionTitle)
                    .copyWith(color: colorScheme.primary),
              ),
            ),
            TextButton(
              onPressed: widget.onSeeAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'home.seeAll'.tr(),
                    style: theme.textTheme.bodySmall
                        ?.merge(AppTextStyles.caption)
                        .copyWith(
                          color: colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: AppSizes.iconSm,
                    color: colorScheme.secondary,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (widget.items.isNotEmpty) ...[
          SizedBox(
            height:
                AppSizes.listCardImageHeight + AppSpacing.xxl + AppSpacing.md,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.items.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                final item = widget.items[index];
                return Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.xxs,
                  ),
                  child: ListingCard(
                    listing: item,
                    isFavourite: widget.isFavourite?.call(item) ?? false,
                    onFavouriteToggle: widget.onFavouriteToggle == null
                        ? null
                        : () => widget.onFavouriteToggle!(item),
                    onTap: widget.onListingTap == null
                        ? null
                        : () => widget.onListingTap!(item),
                  ),
                );
              },
            ),
          ),
          if (widget.items.length > 1) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.items.length, (index) {
                final active = index == _currentPage;
                return AnimatedContainer(
                  duration: AppDurations.fast,
                  margin: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.xxs,
                  ),
                  width: active
                      ? AppSpacing.md
                      : AppSpacing.xs + AppSpacing.xxs,
                  height: AppSpacing.xs + AppSpacing.xxs,
                  decoration: BoxDecoration(
                    color: active
                        ? colorScheme.primary
                        : colorScheme.primary.withValues(alpha: 0.25),
                    borderRadius: AppRadius.chip,
                  ),
                );
              }),
            ),
          ],
        ],
      ],
    );
  }
}
