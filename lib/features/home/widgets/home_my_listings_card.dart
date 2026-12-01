import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Quick-access "My listings" shortcut card shown on [HomePage].
class HomeMyListingsCard extends StatelessWidget {
  const HomeMyListingsCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppRadius.card,
            border: Border.all(
              color: colorScheme.outline,
              width: AppSizes.borderThin,
            ),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              Icon(
                Icons.storefront_outlined,
                color: colorScheme.primary,
                size: AppSizes.iconMd,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'home.myListings'.tr(),
                  style: theme.textTheme.titleMedium
                      ?.merge(AppTextStyles.sectionTitle)
                      .copyWith(color: colorScheme.onSurface),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: colorScheme.primary,
                size: AppSizes.iconSm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
