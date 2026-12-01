import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Location map preview card with stylized vector backdrop and "Maps" action button.
class ListingLocationCard extends StatelessWidget {
  const ListingLocationCard({super.key, required this.address, this.onOpenMap});

  final String address;
  final VoidCallback? onOpenMap;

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
                    lineColor: colorScheme.outline,
                    roadColor: colorScheme.surface,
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
                    onPressed:
                        onOpenMap ??
                        () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'details.mapUnavailable'.tr(
                                  namedArgs: {'address': address},
                                ),
                              ),
                            ),
                          );
                        },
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
  const _MapGridPainter({required this.lineColor, required this.roadColor});

  final Color lineColor;
  final Color roadColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    final roadPaint = Paint()
      ..color = roadColor.withValues(alpha: 0.85)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    for (var x = 0.0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    canvas.drawLine(
      Offset(0, size.height * 0.7),
      Offset(size.width, size.height * 0.25),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.25, 0),
      Offset(size.width * 0.65, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.roadColor != roadColor;
}
