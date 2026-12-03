import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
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

  Future<void> _launchPhone(BuildContext context) async {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      final launched = await launchUrl(uri);
      if (launched || !context.mounted) return;
    } catch (_) {
      if (!context.mounted) return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('details.phoneUnavailable'.tr(namedArgs: {'phone': phone})),
      ),
    );
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    var digits = whatsapp.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.startsWith('0')) {
      digits = '213${digits.substring(1)}';
    }
    final uri = Uri.parse('https://wa.me/$digits');
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched || !context.mounted) return;
    } catch (_) {
      if (!context.mounted) return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'details.whatsappUnavailable'.tr(namedArgs: {'phone': whatsapp}),
        ),
      ),
    );
  }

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
                child: ElevatedButton.icon(
                  onPressed: onCallTap ?? () => _launchPhone(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.secondary.withValues(
                      alpha: 0.22,
                    ),
                    foregroundColor: colorScheme.primary,
                    elevation: 0,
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
                  onPressed: onWhatsAppTap ?? () => _launchWhatsApp(context),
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
