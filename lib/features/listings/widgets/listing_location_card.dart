import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';

/// Location map preview card with stylized vector backdrop and "Maps" action button.
class ListingLocationCard extends StatelessWidget {
  const ListingLocationCard({super.key, required this.address, this.onOpenMap});

  final String address;
  final VoidCallback? onOpenMap;

  Future<void> _launchMaps(BuildContext context) async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': address,
    });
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
        content: Text('details.mapUnavailable'.tr(namedArgs: {'address': address})),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'details.location'.tr(),
          style: theme.textTheme.titleMedium
              ?.merge(AppTextStyles.sectionTitle)
              .copyWith(color: colorScheme.primary),
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: AppRadius.card,
          child: Container(
            height: AppSizes.mapHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.65,
              ),
              borderRadius: AppRadius.card,
              border: Border.all(
                color: colorScheme.outline,
                width: AppSizes.borderThin,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _MapGridPainter(
                    surfaceColor: colorScheme.surface,
                    blockColor: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.45,
                    ),
                    roadColor: colorScheme.surface,
                    minorRoadColor: colorScheme.outline.withValues(alpha: 0.6),
                    parkColor: AppTheme.oliveGreen.withValues(alpha: 0.14),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: colorScheme.secondary,
                        size: AppSizes.iconLg,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Container(
                        padding: AppSpacing.chipInsets,
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withValues(alpha: 0.92),
                          borderRadius: AppRadius.chip,
                        ),
                        child: Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall
                              ?.merge(AppTextStyles.caption)
                              .copyWith(color: colorScheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: AppSpacing.sm,
                  end: AppSpacing.sm,
                  child: ElevatedButton.icon(
                    onPressed: onOpenMap ?? () => _launchMaps(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      minimumSize: const Size(0, AppSizes.filterButton),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.button,
                      ),
                    ),
                    icon: const Icon(
                      Icons.open_in_new_rounded,
                      size: AppSizes.iconSm,
                    ),
                    label: Text(
                      'details.mapsButton'.tr(),
                      style: theme.textTheme.labelMedium
                          ?.merge(AppTextStyles.caption)
                          .copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MapGridPainter extends CustomPainter {
  const _MapGridPainter({
    required this.surfaceColor,
    required this.blockColor,
    required this.roadColor,
    required this.minorRoadColor,
    required this.parkColor,
  });

  final Color surfaceColor;
  final Color blockColor;
  final Color roadColor;
  final Color minorRoadColor;
  final Color parkColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = surfaceColor.withValues(alpha: 0.75),
    );

    final blockPaint = Paint()..color = blockColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, size.height * 0.12, 76, 44),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.62, size.height * 0.56, 92, 46),
        const Radius.circular(6),
      ),
      blockPaint,
    );

    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.72, size.height * 0.14, 68, 42),
      Paint()..color = parkColor,
    );

    final minorPaint = Paint()
      ..color = minorRoadColor
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(0, size.height * 0.35),
      Offset(size.width, size.height * 0.55),
      minorPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.45, 0),
      Offset(size.width * 0.35, size.height),
      minorPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.12, 0),
      Offset(size.width * 0.22, size.height),
      minorPaint,
    );

    final roadPaint = Paint()
      ..color = roadColor
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(0, size.height * 0.76),
      Offset(size.width, size.height * 0.24),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.26, 0),
      Offset(size.width * 0.66, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) =>
      oldDelegate.surfaceColor != surfaceColor ||
      oldDelegate.blockColor != blockColor ||
      oldDelegate.roadColor != roadColor;
}
