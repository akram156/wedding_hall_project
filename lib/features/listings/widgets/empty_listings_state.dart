import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Empty-state view when search or filters return 0 halls or supplies.
class EmptyListingsState extends StatelessWidget {
  const EmptyListingsState({
    super.key,
    required this.title,
    required this.subtitle,
    this.showClearButton = false,
    this.onClearFilters,
  });

  final String title;
  final String subtitle;
  final bool showClearButton;
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.emptyStateIllustration,
              height: AppSizes.emptyStateIllustration,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.55,
                ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: AppSizes.iconLg + AppSpacing.xl,
                    color: colorScheme.primary,
                  ),
                  PositionedDirectional(
                    bottom: 0,
                    end: -AppSpacing.xs,
                    child: Container(
                      width: AppSizes.avatarEditBadge,
                      height: AppSizes.avatarEditBadge,
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.scaffoldBackgroundColor,
                          width: AppSizes.borderSelected,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close_rounded,
                        size: AppSizes.iconSm,
                        color: colorScheme.onSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge
                  ?.merge(AppTextStyles.screenTitle)
                  .copyWith(color: colorScheme.primary),
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.logoSplash + AppSpacing.xxxl + AppSpacing.xl,
              ),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.merge(AppTextStyles.body)
                    .copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
              ),
            ),
            if (showClearButton && onClearFilters != null) ...[
              const SizedBox(height: AppSpacing.xl),
              OutlinedButton(
                onPressed: onClearFilters,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.primary,
                  side: BorderSide(
                    color: colorScheme.primary,
                    width: AppSizes.borderThin,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.button,
                  ),
                  padding: AppSpacing.buttonInsets,
                ),
                child: Text('listings.clearFilters'.tr()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
