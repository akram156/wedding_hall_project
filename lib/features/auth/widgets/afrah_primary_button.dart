import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Full-width pill CTA button styled with the Afrah secondary/dusty-rose color
/// and built-in loading indicator state.
class AfrahPrimaryButton extends StatelessWidget {
  const AfrahPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.secondary,
          foregroundColor: colorScheme.onSecondary,
          disabledBackgroundColor: colorScheme.secondary.withValues(alpha: 0.6),
          disabledForegroundColor: colorScheme.onSecondary,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
                width: AppSizes.iconMd,
                height: AppSizes.iconMd,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.borderSelected,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.onSecondary,
                  ),
                ),
              )
            : Text(
                label,
                style: theme.textTheme.labelLarge
                    ?.merge(AppTextStyles.button)
                    .copyWith(color: colorScheme.onSecondary),
              ),
      ),
    );
  }
}
