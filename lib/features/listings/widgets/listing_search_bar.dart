import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Search bar paired with circular burgundy filter button and active-filter badge.
class ListingSearchBar extends StatelessWidget {
  const ListingSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
    required this.onFilterTap,
    this.activeFilterCount = 0,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onFilterTap;
  final int activeFilterCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.55);

    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              width: AppSizes.fab - AppSpacing.sm,
              height: AppSizes.fab - AppSpacing.sm,
              child: IconButton(
                onPressed: onFilterTap,
                tooltip: 'listings.filterTooltip'.tr(),
                padding: EdgeInsets.zero,
                icon: Container(
                  width: AppSizes.filterButton,
                  height: AppSizes.filterButton,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.card,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.tune_rounded,
                    color: colorScheme.onPrimary,
                    size: AppSizes.iconSm + AppSpacing.xs,
                  ),
                ),
              ),
            ),
            if (activeFilterCount > 0)
              PositionedDirectional(
                top: AppSpacing.xxs,
                end: AppSpacing.xxs,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.xs + AppSpacing.xxs,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.scaffoldBackgroundColor,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: Text(
                    '$activeFilterCount',
                    style: theme.textTheme.labelSmall
                        ?.merge(AppTextStyles.navLabel)
                        .copyWith(
                          color: colorScheme.onSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: SizedBox(
            height: AppSizes.searchBarHeight,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                return TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: theme.textTheme.bodyMedium
                      ?.merge(AppTextStyles.body)
                      .copyWith(color: colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: theme.textTheme.bodySmall
                        ?.merge(AppTextStyles.caption)
                        .copyWith(color: mutedColor),
                    filled: true,
                    fillColor: colorScheme.surface,
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: colorScheme.primary,
                      size: AppSizes.iconMd,
                    ),
                    suffixIcon: value.text.isNotEmpty
                        ? IconButton(
                            onPressed: onClear,
                            tooltip: 'listings.clearSearchTooltip'.tr(),
                            icon: Icon(
                              Icons.close_rounded,
                              color: mutedColor,
                              size: AppSizes.iconSm + AppSpacing.xxs,
                            ),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.button,
                      borderSide: BorderSide(
                        color: colorScheme.outline,
                        width: AppSizes.borderThin,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.button,
                      borderSide: BorderSide(
                        color: colorScheme.outline,
                        width: AppSizes.borderThin,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.button,
                      borderSide: BorderSide(
                        color: colorScheme.secondary,
                        width: AppSizes.borderThin,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
