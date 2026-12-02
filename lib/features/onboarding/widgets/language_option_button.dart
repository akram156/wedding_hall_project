import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Rounded translucent pill button with flag icon used on [LanguageSelectionPage].
class LanguageOptionButton extends StatelessWidget {
  const LanguageOptionButton({
    super.key,
    required this.label,
    required this.flagAsset,
    required this.onTap,
  });

  final String label;
  final String flagAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final foreground = colorScheme.onPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.button,
        child: Container(
          height: AppSizes.buttonHeight - AppSpacing.xs,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                foreground.withValues(alpha: 0.22),
                foreground.withValues(alpha: 0.08),
              ],
            ),
            borderRadius: AppRadius.button,
            border: Border.all(
              color: foreground.withValues(alpha: 0.35),
              width: AppSizes.borderThin,
            ),
          ),
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  flagAsset,
                  width: AppSizes.iconLg,
                  height: AppSizes.iconLg,
                  fit: BoxFit.cover,
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.merge(AppTextStyles.button)
                      .copyWith(color: foreground),
                ),
              ),
              const SizedBox(width: AppSizes.iconLg),
            ],
          ),
        ),
      ),
    );
  }
}
