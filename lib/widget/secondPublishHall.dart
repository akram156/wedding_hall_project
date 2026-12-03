import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/widget/publish_form_support.dart';

class Secondpublishhall extends StatefulWidget {
  const Secondpublishhall({
    super.key,
    required this.draft,
    required this.onBack,
    required this.onNext,
  });

  final PublishListingDraft draft;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  State<Secondpublishhall> createState() => _SecondpublishhallState();
}

class _SecondpublishhallState extends State<Secondpublishhall> {
  final _formKey = GlobalKey<FormState>();

  static const List<String> _featureKeys = <String>[
    'separateRooms',
    'parking',
    'kitchen',
    'airConditioner',
  ];

  Future<void> _chooseDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2030),
      initialDateRange: widget.draft.availabilityRange,
    );

    if (range != null && mounted) {
      setState(() {
        widget.draft.availabilityRange = range;
      });
    }
  }

  void _handleNext() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lang = context.locale.languageCode;
    final range = widget.draft.availabilityRange;
    final dateText = range == null
        ? 'listing.selectDates'.tr()
        : '${DateFormat.yMd(lang).format(range.start)} - ${DateFormat.yMd(lang).format(range.end)}';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('listing.features'.tr()),
                  ..._featureKeys.map((key) {
                    return CheckboxListTile(
                      contentPadding: EdgeInsetsDirectional.zero,
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: colorScheme.secondary,
                      title: Text(
                        'listing.$key'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: AppTextStyles.fsLabel,
                        ),
                      ),
                      value: widget.draft.selectedFeatureKeys.contains(key),
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            widget.draft.selectedFeatureKeys.add(key);
                          } else {
                            widget.draft.selectedFeatureKeys.remove(key);
                          }
                        });
                      },
                    );
                  }),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('listing.numberOfRooms'.tr()),
                      Row(
                        children: [
                          IconButton(
                            onPressed: widget.draft.numberOfRooms > 1
                                ? () {
                                    setState(() {
                                      widget.draft.numberOfRooms--;
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.remove),
                          ),
                          Text('${widget.draft.numberOfRooms}'),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                widget.draft.numberOfRooms++;
                              });
                            },
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(),
                  Text('listing.price'.tr()),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: widget.draft.priceController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: PublishFormHelpers.validatePositiveInt,
                    decoration: PublishFormHelpers.fieldDecoration(
                      context,
                      hint: '0',
                      prefixText: '${'common.dzCurrency'.tr()} ',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s15),
                  Text('listing.availability'.tr()),
                  const SizedBox(height: AppSpacing.sm),
                  InkWell(
                    onTap: _chooseDates,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: InputDecorator(
                      decoration: PublishFormHelpers.fieldDecoration(
                        context,
                        suffixIcon: Icon(
                          Icons.calendar_month,
                          color: colorScheme.secondary,
                        ),
                      ),
                      child: Text(
                        dateText,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: range == null
                              ? colorScheme.onSurface.withValues(
                                  alpha: AppOpacity.hint,
                                )
                              : colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s15),
                  Text('listing.phoneNumber'.tr()),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: widget.draft.phoneController,
                    keyboardType: TextInputType.phone,
                    validator: PublishFormHelpers.validateAlgerianPhone,
                    decoration: PublishFormHelpers.fieldDecoration(
                      context,
                      hint: 'listing.phoneExampleHint'.tr(),
                      suffixIcon: Icon(
                        Icons.phone_outlined,
                        color: colorScheme.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s15),
        Row(
          children: [
            Expanded(
              flex: 1,
              child: ElevatedButton(
                onPressed: widget.onBack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  foregroundColor: colorScheme.primary,
                  minimumSize: const Size(
                    AppSizes.zero,
                    AppSizes.formActionButtonHeight,
                  ),
                ),
                child: Text('listing.back'.tr()),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _handleNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  minimumSize: const Size(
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
