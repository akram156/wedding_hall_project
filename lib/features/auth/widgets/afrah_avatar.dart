import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Circular user avatar used across Sign Up, Profile, and Edit Profile.
///
/// Uses theme colors exclusively (soft tinted fill derived from `colorScheme.secondary`).
class AfrahAvatar extends StatelessWidget {
  const AfrahAvatar({
    super.key,
    this.size = AppSizes.avatarProfile,
    this.showRing = false,
    this.onEditTap,
    this.avatarUrl,
  });

  final double size;
  final bool showRing;
  final VoidCallback? onEditTap;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final avatarFill = Color.alphaBlend(
      colorScheme.secondary.withValues(alpha: 0.25),
      colorScheme.surface,
    );

    final innerSize = showRing ? size - AppSpacing.md : size;

    final avatarCore = Container(
      width: innerSize,
      height: innerSize,
      decoration: BoxDecoration(
        color: avatarFill,
        shape: BoxShape.circle,
        image: avatarUrl != null && avatarUrl!.isNotEmpty
            ? DecorationImage(
                image: NetworkImage(avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
      ),
      alignment: Alignment.center,
      child: avatarUrl == null || avatarUrl!.isEmpty
          ? Icon(
              Icons.person_outline_rounded,
              size: innerSize * 0.52,
              color: colorScheme.secondary,
            )
          : null,
    );

    final framedAvatar = showRing
        ? Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colorScheme.primary,
                width: AppSizes.borderThin,
              ),
            ),
            alignment: Alignment.center,
            child: avatarCore,
          )
        : avatarCore;

    if (onEditTap == null) {
      return framedAvatar;
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(child: framedAvatar),
          PositionedDirectional(
            bottom: 0,
            end: 0,
            child: Semantics(
              button: true,
              label: 'auth.editAvatarTooltip'.tr(),
              child: Tooltip(
                message: 'auth.editAvatarTooltip'.tr(),
                child: Material(
                  color: Colors.transparent,
                  child: InkResponse(
                    onTap: onEditTap,
                    radius: AppSpacing.xl,
                    child: Container(
                      width: AppSizes.avatarEditBadge + AppSpacing.xs,
                      height: AppSizes.avatarEditBadge + AppSpacing.xs,
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.edit_outlined,
                        size: AppSizes.iconSm,
                        color: colorScheme.onSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
