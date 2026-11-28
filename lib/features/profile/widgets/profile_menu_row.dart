import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Grouped rounded surface card containing one or more [ProfileMenuRow] items
/// separated by thin dividers.
class ProfileMenuGroup extends StatelessWidget {
  const ProfileMenuGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: colorScheme.outline,
          width: AppSizes.borderThin,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: AppSizes.borderThin,
                thickness: AppSizes.borderThin,
                color: colorScheme.outline,
              ),
          ],
        ],
      ),
    );
  }
}

/// Reusable menu row used throughout the Profile screen.
///
/// Displays a leading icon, localized label, optional trailing value text,
/// and a directional trailing icon (auto-mirrors in RTL).
class ProfileMenuRow extends StatelessWidget {
  const ProfileMenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingText,
    this.trailingIcon,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailingText;
  final IconData? trailingIcon;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final iconColor = isDestructive ? colorScheme.error : colorScheme.secondary;
    final textColor = isDestructive
        ? colorScheme.error
        : colorScheme.onSurface.withValues(alpha: 0.85);
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.55);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Icon(icon, size: AppSizes.iconMd, color: iconColor),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium
                      ?.merge(AppTextStyles.body)
                      .copyWith(color: textColor),
                ),
              ),
              if (trailingText != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Text(
                  trailingText!,
                  style: theme.textTheme.bodySmall
                      ?.merge(AppTextStyles.caption)
                      .copyWith(color: mutedColor),
                ),
              ],
              const SizedBox(width: AppSpacing.xs),
              Icon(
                trailingIcon ?? Icons.chevron_right,
                size: AppSizes.iconSm + AppSpacing.xs,
                color: mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
