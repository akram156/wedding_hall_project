import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_primary_button.dart';
import 'package:wedding_hall_project/features/listings/models/algeria_locations.dart';
import 'package:wedding_hall_project/features/listings/models/listing_filter.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/widgets/listing_card.dart';

/// Keyboard-safe filter bottom sheet for Wedding Halls and Wedding Supplies.
class ListingFilterBottomSheet extends StatefulWidget {
  const ListingFilterBottomSheet({
    super.key,
    required this.type,
    required this.initialFilter,
  });

  final ListingType type;
  final ListingFilter initialFilter;

  static Future<ListingFilter?> show(
    BuildContext context, {
    required ListingType type,
    required ListingFilter initialFilter,
  }) {
    return showModalBottomSheet<ListingFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.bottomSheet),
      builder: (_) =>
          ListingFilterBottomSheet(type: type, initialFilter: initialFilter),
    );
  }

  @override
  State<ListingFilterBottomSheet> createState() =>
      _ListingFilterBottomSheetState();
}

class _ListingFilterBottomSheetState extends State<ListingFilterBottomSheet> {
  String? _wilayaEn;
  String? _communeEn;
  SupplyCategory? _category;
  DateTime? _availabilityDate;
  late RangeValues _priceRange;
  late final TextEditingController _capacityController;

  @override
  void initState() {
    super.initState();
    _wilayaEn = widget.initialFilter.wilayaEn;
    _communeEn = widget.initialFilter.communeEn;
    _category = widget.initialFilter.category;
    _availabilityDate = widget.initialFilter.availabilityDate;
    _priceRange = RangeValues(
      widget.initialFilter.minPrice,
      widget.initialFilter.maxPrice,
    );
    _capacityController = TextEditingController(
      text: widget.initialFilter.minCapacity?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _availabilityDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _availabilityDate = picked);
    }
  }

  void _reset() {
    setState(() {
      _wilayaEn = null;
      _communeEn = null;
      _category = null;
      _availabilityDate = null;
      _priceRange = const RangeValues(
        ListingFilter.defaultMinPrice,
        ListingFilter.defaultMaxPrice,
      );
      _capacityController.clear();
    });
  }

  void _apply() {
    final parsedCapacity = int.tryParse(_capacityController.text.trim());
    Navigator.of(context).pop(
      ListingFilter(
        wilayaEn: _wilayaEn,
        communeEn: _communeEn,
        minCapacity: widget.type == ListingType.hall ? parsedCapacity : null,
        category: widget.type == ListingType.supply ? _category : null,
        availabilityDate: _availabilityDate,
        minPrice: _priceRange.start,
        maxPrice: _priceRange.end,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lang = context.locale.languageCode;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final selectedWilaya = AlgeriaLocations.findByNameEn(_wilayaEn);
    final communes = selectedWilaya?.communes ?? const <AlgeriaCommune>[];

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.only(bottom: bottomInset),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.bottomSheetPadding,
            AppSpacing.lg,
            AppSpacing.bottomSheetPadding,
            AppSpacing.bottomSheetPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TextButton(
                    onPressed: _reset,
                    child: Text(
                      'filter.reset'.tr(),
                      style: theme.textTheme.bodySmall
                          ?.merge(AppTextStyles.caption)
                          .copyWith(color: colorScheme.secondary),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'filter.title'.tr(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge
                          ?.merge(AppTextStyles.screenTitle)
                          .copyWith(color: colorScheme.primary),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'common.close'.tr(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colorScheme.primary,
                      size: AppSizes.iconMd,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _FilterLabel('filter.wilaya'.tr()),
              const SizedBox(height: AppSpacing.xs),
              DropdownButtonFormField<String>(
                initialValue: _wilayaEn,
                isExpanded: true,
                decoration: _fieldDecoration(
                  context,
                  hintText: 'filter.selectWilaya'.tr(),
                ),
                items: AlgeriaLocations.wilayas
                    .map(
                      (wilaya) => DropdownMenuItem<String>(
                        value: wilaya.nameEn,
                        child: Text(wilaya.localizedName(lang)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _wilayaEn = value;
                    _communeEn = null;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _FilterLabel('filter.commune'.tr()),
              const SizedBox(height: AppSpacing.xs),
              DropdownButtonFormField<String>(
                initialValue: _communeEn,
                isExpanded: true,
                decoration: _fieldDecoration(
                  context,
                  hintText: 'filter.selectCommune'.tr(),
                ),
                items: communes
                    .map(
                      (commune) => DropdownMenuItem<String>(
                        value: commune.nameEn,
                        child: Text(commune.localizedName(lang)),
                      ),
                    )
                    .toList(),
                onChanged: communes.isEmpty
                    ? null
                    : (value) => setState(() => _communeEn = value),
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.type == ListingType.hall) ...[
                _FilterLabel('filter.capacity'.tr()),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  controller: _capacityController,
                  keyboardType: TextInputType.number,
                  decoration: _fieldDecoration(
                    context,
                    hintText: 'filter.capacityHint'.tr(),
                  ),
                ),
              ] else ...[
                _FilterLabel('filter.category'.tr()),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<SupplyCategory>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: _fieldDecoration(
                    context,
                    hintText: 'filter.selectCategory'.tr(),
                  ),
                  items: SupplyCategory.values
                      .map(
                        (cat) => DropdownMenuItem<SupplyCategory>(
                          value: cat,
                          child: Text(cat.translationKey.tr()),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _category = value),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              _FilterLabel('filter.availability'.tr()),
              const SizedBox(height: AppSpacing.xs),
              InkWell(
                onTap: _pickDate,
                borderRadius: AppRadius.field,
                child: InputDecorator(
                  decoration: _fieldDecoration(
                    context,
                    hintText: 'filter.pickDate'.tr(),
                    suffixIcon: Icon(
                      Icons.calendar_month_outlined,
                      color: colorScheme.primary,
                      size: AppSizes.iconMd,
                    ),
                  ),
                  child: Text(
                    _availabilityDate == null
                        ? 'filter.pickDate'.tr()
                        : DateFormat.yMMMd(lang).format(_availabilityDate!),
                    style: theme.textTheme.bodyMedium
                        ?.merge(AppTextStyles.body)
                        .copyWith(
                          color: _availabilityDate == null
                              ? colorScheme.onSurface.withValues(alpha: 0.55)
                              : colorScheme.onSurface,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _FilterLabel('filter.priceRange'.tr()),
              RangeSlider(
                values: _priceRange,
                min: ListingFilter.defaultMinPrice,
                max: ListingFilter.defaultMaxPrice,
                divisions: 20,
                activeColor: colorScheme.primary,
                inactiveColor: colorScheme.outline,
                onChanged: (values) => setState(() => _priceRange = values),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${ListingCard.formatPrice(_priceRange.start.round())} ${'common.dzCurrency'.tr()}',
                    style: theme.textTheme.bodySmall
                        ?.merge(AppTextStyles.caption)
                        .copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                  ),
                  Text(
                    '${ListingCard.formatPrice(_priceRange.end.round())} ${'common.dzCurrency'.tr()}',
                    style: theme.textTheme.bodySmall
                        ?.merge(AppTextStyles.caption)
                        .copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AfrahPrimaryButton(
                label: 'filter.applyFilter'.tr(),
                onPressed: _apply,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(
    BuildContext context, {
    required String hintText,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.55);

    final border = OutlineInputBorder(
      borderRadius: AppRadius.field,
      borderSide: BorderSide(
        color: colorScheme.outline,
        width: AppSizes.borderThin,
      ),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: theme.textTheme.bodyMedium
          ?.merge(AppTextStyles.body)
          .copyWith(color: mutedColor),
      filled: true,
      fillColor: colorScheme.surface,
      contentPadding: AppSpacing.fieldInsets,
      suffixIcon: suffixIcon,
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.field,
        borderSide: BorderSide(
          color: colorScheme.secondary,
          width: AppSizes.borderThin,
        ),
      ),
    );
  }
}

class _FilterLabel extends StatelessWidget {
  const _FilterLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall
          ?.merge(AppTextStyles.caption)
          .copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
            fontWeight: FontWeight.w600,
          ),
    );
  }
}
