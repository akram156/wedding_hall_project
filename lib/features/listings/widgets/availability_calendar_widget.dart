import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';

/// Interactive monthly availability calendar showing Available (olive green)
/// and Booked (burgundy) dates with month navigation and color legend.
class AvailabilityCalendarWidget extends StatefulWidget {
  const AvailabilityCalendarWidget({
    super.key,
    required this.listing,
    this.initialMonth,
  });

  final ListingModel listing;
  final DateTime? initialMonth;

  @override
  State<AvailabilityCalendarWidget> createState() =>
      _AvailabilityCalendarWidgetState();
}

class _AvailabilityCalendarWidgetState
    extends State<AvailabilityCalendarWidget> {
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    final seed =
        widget.initialMonth ??
        (widget.listing.bookedDates.isNotEmpty
            ? widget.listing.bookedDates.first
            : DateTime.now());
    _focusedMonth = DateTime(seed.year, seed.month);
  }

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(
        _focusedMonth.year,
        _focusedMonth.month + offset,
      );
    });
  }

  List<String> _weekdayLabels(String lang) {
    // Monday (2026-11-30) through Sunday (2026-12-06)
    final monday = DateTime(2026, 11, 30);
    return List.generate(7, (index) {
      final day = monday.add(Duration(days: index));
      final formatted = DateFormat.E(lang).format(day);
      return formatted.length > 2 && lang != 'ar'
          ? formatted.substring(0, 2)
          : formatted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lang = context.locale.languageCode;

    final firstDayOfMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      1,
    );
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final leadingEmpty = firstDayOfMonth.weekday - 1; // Monday = 0
    final totalCells = ((leadingEmpty + daysInMonth) / 7).ceil() * 7;
    final weekdays = _weekdayLabels(lang);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'details.availabilityCalendar'.tr(),
          style: theme.textTheme.titleMedium
              ?.merge(AppTextStyles.sectionTitle)
              .copyWith(color: colorScheme.primary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppRadius.card,
            border: Border.all(
              color: colorScheme.outline,
              width: AppSizes.borderThin,
            ),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat.yMMMM(lang).format(_focusedMonth),
                      style: theme.textTheme.titleSmall
                          ?.merge(AppTextStyles.sectionTitle)
                          .copyWith(color: colorScheme.primary),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    tooltip: 'details.previousMonthTooltip'.tr(),
                    icon: Icon(
                      Icons.chevron_left_rounded,
                      color: colorScheme.primary,
                      size: AppSizes.iconMd,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    tooltip: 'details.nextMonthTooltip'.tr(),
                    icon: Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.primary,
                      size: AppSizes.iconMd,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: weekdays
                    .map(
                      (label) => Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: theme.textTheme.bodySmall
                                ?.merge(AppTextStyles.caption)
                                .copyWith(
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.sm),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: totalCells,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: AppSpacing.xs,
                  crossAxisSpacing: AppSpacing.xs,
                ),
                itemBuilder: (context, index) {
                  final dayNumber = index - leadingEmpty + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const SizedBox.shrink();
                  }

                  final dayDate = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month,
                    dayNumber,
                  );
                  final isBooked = widget.listing.isDateBooked(dayDate);
                  final isAvailable =
                      !isBooked && widget.listing.isDateAvailable(dayDate);

                  Color? fillColor;
                  Color textColor = colorScheme.onSurface;
                  if (isBooked) {
                    fillColor = colorScheme.primary;
                    textColor = colorScheme.onPrimary;
                  } else if (isAvailable) {
                    fillColor = AppTheme.oliveGreen;
                    textColor = Colors.white;
                  }

                  return Center(
                    child: Container(
                      width: AppSizes.calendarDay,
                      height: AppSizes.calendarDay,
                      decoration: BoxDecoration(
                        color: fillColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$dayNumber',
                        style: theme.textTheme.bodySmall
                            ?.merge(AppTextStyles.caption)
                            .copyWith(
                              color: textColor,
                              fontWeight: (isBooked || isAvailable)
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  _LegendItem(
                    color: AppTheme.oliveGreen,
                    label: 'details.available'.tr(),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  _LegendItem(
                    color: colorScheme.primary,
                    label: 'details.booked'.tr(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.iconSm,
          height: AppSizes.iconSm,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: theme.textTheme.bodySmall
              ?.merge(AppTextStyles.caption)
              .copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
        ),
      ],
    );
  }
}
