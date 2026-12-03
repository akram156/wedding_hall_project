import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Top swipeable image gallery with pagination dots, back button, and heart toggle.
class ListingImageGallery extends StatefulWidget {
  const ListingImageGallery({
    super.key,
    required this.imageAssets,
    this.memoryImages = const [],
    required this.isFavourite,
    this.onBack,
    this.onFavouriteToggle,
  });

  final List<String> imageAssets;
  final List<Uint8List> memoryImages;
  final bool isFavourite;
  final VoidCallback? onBack;
  final VoidCallback? onFavouriteToggle;

  @override
  State<ListingImageGallery> createState() => _ListingImageGalleryState();
}

class _ListingImageGalleryState extends State<ListingImageGallery> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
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
    final totalCount =
        widget.memoryImages.length + widget.imageAssets.length;
    final hasAny = totalCount > 0;
    final itemCount = hasAny ? totalCount : 1;

    return SizedBox(
      height: AppSizes.detailsImageHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: itemCount,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              if (!hasAny) {
                return Image.asset(
                  'assets/images/sample_hall.png',
                  fit: BoxFit.cover,
                );
              }
              if (index < widget.memoryImages.length) {
                return Image.memory(
                  widget.memoryImages[index],
                  fit: BoxFit.cover,
                );
              }
              final assetPath =
                  widget.imageAssets[index - widget.memoryImages.length];
              return Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: colorScheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: colorScheme.secondary,
                    size: AppSizes.iconLg,
                  ),
                ),
              );
            },
          ),
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _OverlayCircleButton(
                      icon: Icons.arrow_back,
                      tooltip: 'common.backTooltip'.tr(),
                      onPressed:
                          widget.onBack ??
                          () => Navigator.of(context).maybePop(),
                    ),
                    _OverlayCircleButton(
                      icon: widget.isFavourite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      tooltip: widget.isFavourite
                          ? 'favourites.removeFavouriteTooltip'.tr()
                          : 'listings.favouriteTooltip'.tr(),
                      onPressed: widget.onFavouriteToggle,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (itemCount > 1) ...[
            PositionedDirectional(
              start: AppSpacing.xs,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  onPressed: _currentPage > 0
                      ? () => _pageController.previousPage(
                          duration: AppDurations.fast,
                          curve: Curves.easeOut,
                        )
                      : null,
                  icon: Icon(
                    Icons.chevron_left_rounded,
                    color: colorScheme.onPrimary.withValues(alpha: 0.85),
                    size: AppSizes.iconLg,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              end: AppSpacing.xs,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  onPressed: _currentPage < itemCount - 1
                      ? () => _pageController.nextPage(
                          duration: AppDurations.fast,
                          curve: Curves.easeOut,
                        )
                      : null,
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.onPrimary.withValues(alpha: 0.85),
                    size: AppSizes.iconLg,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: AppSpacing.md,
              start: 0,
              end: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(itemCount, (index) {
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
                          ? colorScheme.onPrimary
                          : colorScheme.onPrimary.withValues(alpha: 0.45),
                      borderRadius: AppRadius.chip,
                    ),
                  );
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OverlayCircleButton extends StatelessWidget {
  const _OverlayCircleButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: AppSizes.fab - AppSpacing.sm,
      height: AppSizes.fab - AppSpacing.sm,
      child: Material(
        color: theme.scaffoldBackgroundColor.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        elevation: 2,
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          icon: Icon(icon, color: colorScheme.primary, size: AppSizes.iconMd),
        ),
      ),
    );
  }
}
