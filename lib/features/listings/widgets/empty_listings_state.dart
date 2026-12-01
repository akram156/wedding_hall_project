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
            Image.asset(
              'assets/images/empty_halls_supplies.png',
              width: AppSizes.emptyStateIllustration,
              height: AppSizes.emptyStateIllustration,
              fit: BoxFit.contain,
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
