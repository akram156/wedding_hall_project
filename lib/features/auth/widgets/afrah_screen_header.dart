import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Top bar matching the Figma header (ivory surface, subtle bottom shadow,
/// directional back arrow, and bold maroon title).
class AfrahScreenHeader extends StatelessWidget {
  const AfrahScreenHeader({
    super.key,
    required this.title,
    this.onBack,
    this.showBackButton = true,
  });

  final String title;
  final VoidCallback? onBack;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canPop = Navigator.of(context).canPop();
    final shouldShowBack = showBackButton && (onBack != null || canPop);

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: AppShadows.card,
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: AppSizes.appBarHeight,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.sm,
            ),
            child: Row(
              children: [
                if (shouldShowBack)
                  IconButton(
                    onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                    tooltip: 'common.backTooltip'.tr(),
                    icon: Icon(
                      Icons.arrow_back,
                      color: colorScheme.primary,
                      size: AppSizes.iconMd,
                    ),
                  )
                else
                  const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge
                        ?.merge(AppTextStyles.screenTitle)
                        .copyWith(color: colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
