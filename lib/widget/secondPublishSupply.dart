import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/widget/publish_form_support.dart';

class SecondPublishSupply extends StatefulWidget {
  const SecondPublishSupply({
    super.key,
    required this.draft,
    required this.onBack,
    required this.onSubmit,
    this.isEditing = false,
  });

  final PublishListingDraft draft;
  final VoidCallback onBack;
  final Future<void> Function() onSubmit;
  final bool isEditing;

  @override
  State<SecondPublishSupply> createState() => _SecondPublishSupplyState();
}

class _SecondPublishSupplyState extends State<SecondPublishSupply> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  bool _isSubmitting = false;

  static const List<String> _units = <String>[
    'listing.piece',
    'listing.set',
    'listing.box',
    'listing.pack',
    'listing.dozen',
    'listing.other',
  ];

  Future<void> _pickCoverImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        widget.draft.coverBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('listing.imagePickFailed'.tr())),
      );
    }
  }

  Future<void> _pickSupplyImages() async {
    final remainingImages = 5 - widget.draft.extraBytes.length;
    if (remainingImages <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('listing.maximumImagesAllowed'.tr())),
      );
      return;
    }

    try {
      final images = await _picker.pickMultiImage(imageQuality: 80);
      if (images.isEmpty) return;

      final pickedBytes = await Future.wait(
        images.take(remainingImages).map((e) => e.readAsBytes()),
      );
      if (!mounted) return;
      setState(() {
        widget.draft.extraBytes.addAll(pickedBytes);
      });

      if (images.length > remainingImages) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('listing.onlyFiveAdditionalImages'.tr())),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('listing.imagePickFailed'.tr())),
      );
    }
  }

  void _removeSupplyImage(int index) {
    setState(() {
      widget.draft.extraBytes.removeAt(index);
    });
  }

  Future<void> _chooseAvailability() async {
    final now = DateTime.now();
    final dates = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2030),
      initialDateRange: widget.draft.availabilityRange,
    );

    if (dates != null && mounted) {
      setState(() {
        widget.draft.availabilityRange = dates;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (!widget.draft.hasAnyImage) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('listing.coverImageRequired'.tr())),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.onSubmit();
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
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
    final hasExistingAsset =
        widget.draft.coverBytes == null &&
        widget.draft.existingImageAssets.isNotEmpty;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'listing.numberOfUnits'.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: AppTextStyles.fsSmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s7),
                  TextFormField(
                    controller: widget.draft.unitsController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: PublishFormHelpers.fieldDecoration(
                      context,
                      hint: 'listing.countableSupplyHint'.tr(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s18),
                  Text(
                    'listing.price'.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: AppTextStyles.fsSmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s7),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: widget.draft.priceController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: PublishFormHelpers.validatePositiveInt,
                          decoration: PublishFormHelpers.fieldDecoration(
                            context,
                            hint: '0',
                            prefixText: '${'common.dzCurrency'.tr()} ',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<String>(
                          initialValue: widget.draft.selectedUnit,
                          isExpanded: true,
                          decoration: PublishFormHelpers.fieldDecoration(
                            context,
                            hint: 'listing.unit'.tr(),
                          ),
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            size: AppSizes.d20,
                          ),
                          items: _units.map((unit) {
                            return DropdownMenuItem<String>(
                              value: unit,
                              child: Text(
                                unit.tr(),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: AppTextStyles.fsSmall,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              widget.draft.selectedUnit = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s18),
                  Text(
                    'listing.phoneNumber'.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: AppTextStyles.fsSmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s7),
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
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    activeThumbColor: colorScheme.secondary,
                    title: Text(
                      'listing.deliveryAvailable'.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: AppTextStyles.fsSmall,
                      ),
                    ),
                    value: widget.draft.deliveryAvailable,
                    onChanged: (value) {
                      setState(() {
                        widget.draft.deliveryAvailable = value;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'listing.availability'.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: AppTextStyles.fsSmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s7),
                  InkWell(
                    onTap: _chooseAvailability,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: InputDecorator(
                      decoration:
                          PublishFormHelpers.fieldDecoration(
                            context,
                            hint: 'listing.selectDates'.tr(),
                          ).copyWith(
                            suffixIcon: Icon(
                              Icons.calendar_month,
                              color: colorScheme.secondary,
                            ),
                          ),
                      child: Text(
                        dateText,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: AppTextStyles.fsSmall,
                          color: range == null
                              ? colorScheme.onSurface.withValues(
                                  alpha: AppOpacity.hint,
                                )
                              : colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s18),
                  InkWell(
                    onTap: _pickCoverImage,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Container(
                      width: double.infinity,
                      height: AppSizes.d115,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: widget.draft.coverBytes == null && !hasExistingAsset
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: colorScheme.secondary,
                                  size: AppSizes.d27,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'listing.addCoverImage'.tr(),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.secondary,
                                    fontSize: AppTextStyles.fsSmall,
                                  ),
                                ),
                              ],
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.thumbnail,
                                  ),
                                  child: widget.draft.coverBytes != null
                                      ? Image.memory(
                                          widget.draft.coverBytes!,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          widget
                                              .draft
                                              .existingImageAssets
                                              .first,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                if (widget.draft.coverBytes != null)
                                  PositionedDirectional(
                                    top: AppSpacing.xxs,
                                    end: AppSpacing.xxs,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          widget.draft.coverBytes = null;
                                        });
                                      },
                                      child: CircleAvatar(
                                        radius: AppSizes.d11,
                                        backgroundColor: colorScheme.surface,
                                        child: Icon(
                                          Icons.close,
                                          size: AppSizes.d14,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  InkWell(
                    onTap: _pickSupplyImages,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Container(
                      width: double.infinity,
                      height: AppSizes.d115,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            color: colorScheme.secondary,
                            size: AppSizes.d27,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'listing.addSupplyImages'.tr(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.secondary,
                              fontSize: AppTextStyles.fsSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.draft.extraBytes.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: AppSizes.d75,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.draft.extraBytes.length,
                        itemBuilder: (context, index) {
                          return Container(
                            width: AppSizes.d85,
                            margin: const EdgeInsetsDirectional.only(
                              end: AppSpacing.sm,
                            ),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.fieldSmall,
                                  ),
                                  child: Image.memory(
                                    widget.draft.extraBytes[index],
                                    width: AppSizes.d85,
                                    height: AppSizes.d75,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                PositionedDirectional(
                                  top: AppSpacing.xxs,
                                  end: AppSpacing.xxs,
                                  child: GestureDetector(
                                    onTap: () => _removeSupplyImage(index),
                                    child: CircleAvatar(
                                      radius: AppSizes.d11,
                                      backgroundColor: colorScheme.surface,
                                      child: Icon(
                                        Icons.close,
                                        size: AppSizes.d14,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : widget.onBack,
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
                onPressed: _isSubmitting ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.secondary,
                  foregroundColor: colorScheme.onSecondary,
                  minimumSize: const Size(
                    AppSizes.zero,
                    AppSizes.formActionButtonHeight,
                  ),
                ),
                child: _isSubmitting
                    ? SizedBox(
                        width: AppSizes.iconMd,
                        height: AppSizes.iconMd,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onSecondary,
                        ),
                      )
                    : Text(
                        widget.isEditing
                            ? 'listing.update'.tr()
                            : 'listing.publish'.tr(),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
