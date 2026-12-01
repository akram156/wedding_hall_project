import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Bottom sticky/footer contact bar with Phone and WhatsApp pill actions.
class ListingContactBar extends StatelessWidget {
  const ListingContactBar({
    super.key,
    required this.phone,
    required this.whatsapp,
    this.onCallTap,
    this.onWhatsAppTap,
  });

  final String phone;
  final String whatsapp;
  final VoidCallback? onCallTap;
  final VoidCallback? onWhatsAppTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.screenH,
          AppSpacing.sm,
          AppSpacing.screenH,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: AppSizes.buttonHeight,
                child: OutlinedButton.icon(
                  onPressed:
                      onCallTap ??
                      () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'details.phoneUnavailable'.tr(
                                namedArgs: {'phone': phone},
                              ),
                            ),
                          ),
                        );
                      },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.45),
                    foregroundColor: colorScheme.primary,
                    side: BorderSide(
                      color: colorScheme.outline,
                      width: AppSizes.borderThin,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.button,
                    ),
                  ),
                  icon: Icon(
                    Icons.phone_outlined,
                    color: colorScheme.primary,
                    size: AppSizes.iconMd,
                  ),
                  label: Text(
                    'details.phone'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge
                        ?.merge(AppTextStyles.button)
                        .copyWith(color: colorScheme.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: SizedBox(
                height: AppSizes.buttonHeight,
                child: ElevatedButton.icon(
                  onPressed:
                      onWhatsAppTap ??
                      () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'details.whatsappUnavailable'.tr(
                                namedArgs: {'phone': whatsapp},
                              ),
                            ),
                          ),
                        );
                      },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.button,
                    ),
                    elevation: 0,
                  ),
                  icon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: colorScheme.onPrimary,
                    size: AppSizes.iconMd,
                  ),
                  label: Text(
                    'details.whatsapp'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge
                        ?.merge(AppTextStyles.button)
                        .copyWith(color: colorScheme.onPrimary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
