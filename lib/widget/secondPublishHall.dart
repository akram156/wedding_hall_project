import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';

class Secondpublishhall extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onNext;

  Secondpublishhall({super.key, required this.onBack, required this.onNext});

  @override
  State<Secondpublishhall> createState() => _SecondpublishhallState();
}

class _SecondpublishhallState extends State<Secondpublishhall> {
  int numberOfRooms = 1;
  DateTime? selectedDate;

  final Set<String> selectedFeatures = {};

  final List<String> features = [
    'listing.separateRooms',
    'listing.parking',
    'listing.kitchen',
    'listing.airConditioner',
  ];

  // Reusable decoration for text fields
  InputDecoration fieldDecoration({
    String? hint,
    String? prefixText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
      ),
    );
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      initialDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Form content
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Features
                Text('listing.features'.tr()),

                ...features.map((feature) {
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: Theme.of(context).colorScheme.secondary,
                    title: Text(
                      feature.tr(),
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: AppTextStyles.fsLabel,
                      ),
                    ),
                    value: selectedFeatures.contains(feature),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          selectedFeatures.add(feature);
                        } else {
                          selectedFeatures.remove(feature);
                        }
                      });
                    },
                  );
                }),

                Divider(),

                // Number of rooms
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('listing.numberOfRooms'.tr()),
                    Row(
                      children: [
                        IconButton(
                          onPressed: numberOfRooms > 1
                              ? () {
                                  setState(() {
                                    numberOfRooms--;
                                  });
                                }
                              : null,
                          icon: Icon(Icons.remove),
                        ),
                        Text('$numberOfRooms'),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              numberOfRooms++;
                            });
                          },
                          icon: Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),

                Divider(),

                // Price
                Text('listing.price'.tr()),
                SizedBox(height: AppSpacing.sm),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration(
                    hint: '0',
                    prefixText: '${'common.dzCurrency'.tr()} ',
                  ),
                ),

                SizedBox(height: AppSpacing.s15),

                // Availability
                Text('listing.availability'.tr()),
                SizedBox(height: AppSpacing.sm),

                InkWell(
                  onTap: chooseDate,
                  child: InputDecorator(
                    decoration: fieldDecoration(
                      suffixIcon: Icon(
                        Icons.calendar_month,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    child: Text(
                      selectedDate == null
                          ? 'listing.selectDates'.tr()
                          : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: selectedDate == null
                            ? Theme.of(context).colorScheme.onSurface
                                  .withValues(alpha: AppOpacity.hint)
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: AppSpacing.s15),

                // Phone number
                Text('listing.phoneNumber'.tr()),
                SizedBox(height: AppSpacing.sm),
                TextField(
                  keyboardType: TextInputType.phone,
                  decoration: fieldDecoration(
                    hint: 'listing.phoneExampleHint'.tr(),
                    suffixIcon: Icon(
                      Icons.phone_outlined,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: AppSpacing.s15),

        // Navigation buttons
        Row(
          children: [
            Expanded(
              flex: 1,
              child: ElevatedButton(
                onPressed: widget.onBack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  minimumSize: Size(
                    AppSizes.zero,
                    AppSizes.formActionButtonHeight,
                  ),
                ),
                child: Text('listing.back'.tr()),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: widget.onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  minimumSize: Size(
                    AppSizes.zero,
                    AppSizes.formActionButtonHeight,
                  ),
                ),
                child: Text('listing.next'.tr()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
