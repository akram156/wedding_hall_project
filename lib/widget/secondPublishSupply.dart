import 'dart:io';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wedding_hall_project/pages/confirmPublication.dart';

class SecondPublishSupply extends StatefulWidget {
  final VoidCallback onBack;

  SecondPublishSupply({super.key, required this.onBack});

  @override
  State<SecondPublishSupply> createState() => _SecondPublishSupplyState();
}

class _SecondPublishSupplyState extends State<SecondPublishSupply> {
  final ImagePicker picker = ImagePicker();

  final TextEditingController unitsController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  XFile? coverImage;
  List<XFile> supplyImages = [];

  String? selectedUnit;
  DateTimeRange? availability;

  final List<String> units = [
    'listing.piece',
    'listing.set',
    'listing.box',
    'listing.pack',
    'listing.dozen',
    'listing.other',
  ];

  // Common decoration for text fields
  InputDecoration fieldDecoration({String? hint, String? prefixText}) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: AppOpacity.hint),
        fontSize: AppTextStyles.fsSmall,
      ),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.s14,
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

  // Select cover image
  Future<void> pickCoverImage() async {
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        coverImage = image;
      });
    }
  }

  // Select additional supply images
  Future<void> pickSupplyImages() async {
    final remainingImages = 5 - supplyImages.length;

    if (remainingImages <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('listing.maximumImagesAllowed'.tr())),
      );
      return;
    }

    final images = await picker.pickMultiImage(imageQuality: 80);

    if (images.isNotEmpty) {
      setState(() {
        supplyImages.addAll(images.take(remainingImages));
      });

      if (images.length > remainingImages && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('listing.onlyFiveAdditionalImages'.tr())),
        );
      }
    }
  }

  // Remove additional image
  void removeSupplyImage(int index) {
    setState(() {
      supplyImages.removeAt(index);
    });
  }

  // Select availability dates
  Future<void> chooseAvailability() async {
    final dates = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      initialDateRange: availability,
    );

    if (dates != null) {
      setState(() {
        availability = dates;
      });
    }
  }

  @override
  void dispose() {
    unitsController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Scrollable form
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Number of units
                Text(
                  'listing.numberOfUnits'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: AppTextStyles.fsSmall,
                  ),
                ),

                SizedBox(height: AppSpacing.s7),

                TextField(
                  controller: unitsController,
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration(
                    hint: 'listing.countableSupplyHint'.tr(),
                  ),
                ),

                SizedBox(height: AppSpacing.s18),

                // Price and unit
                Text(
                  'listing.price'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: AppTextStyles.fsSmall,
                  ),
                ),

                SizedBox(height: AppSpacing.s7),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: fieldDecoration(
                          hint: '0',
                          prefixText: '${'common.dzCurrency'.tr()} ',
                        ),
                      ),
                    ),

                    SizedBox(width: AppSpacing.sm),

                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        value: selectedUnit,
                        decoration: fieldDecoration(hint: 'listing.unit'.tr()),
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          size: AppSizes.d20,
                        ),
                        items: units.map((unit) {
                          return DropdownMenuItem<String>(
                            value: unit,
                            child: Text(
                              unit.tr(),
                              style: Theme.of(context).textTheme.bodyMedium!
                                  .copyWith(fontSize: AppTextStyles.fsSmall),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedUnit = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.s18),

                // Availability
                Text(
                  'listing.availability'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: AppTextStyles.fsSmall,
                  ),
                ),

                SizedBox(height: AppSpacing.s7),

                InkWell(
                  onTap: chooseAvailability,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: InputDecorator(
                    decoration:
                        fieldDecoration(
                          hint: 'listing.selectDates'.tr(),
                        ).copyWith(
                          suffixIcon: Icon(
                            Icons.keyboard_arrow_down,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                    child: Text(
                      availability == null
                          ? 'listing.selectDates'.tr()
                          : '${availability!.start.day}/${availability!.start.month}/${availability!.start.year} - ${availability!.end.day}/${availability!.end.month}/${availability!.end.year}',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: AppTextStyles.fsSmall,
                        color: availability == null
                            ? Theme.of(context).colorScheme.onSurface
                                  .withValues(alpha: AppOpacity.hint)
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: AppSpacing.s18),

                // Cover image selector
                InkWell(
                  onTap: pickCoverImage,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Container(
                    width: double.infinity,
                    height: AppSizes.d115,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: coverImage == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                color: Theme.of(context).colorScheme.secondary,
                                size: AppSizes.d27,
                              ),
                              SizedBox(height: AppSpacing.sm),
                              Text(
                                'listing.addCoverImage'.tr(),
                                style: Theme.of(context).textTheme.bodyMedium!
                                    .copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondary,
                                      fontSize: AppTextStyles.fsSmall,
                                    ),
                              ),
                            ],
                          )
                        : Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.thumbnail,
                                ),
                                child: Image.file(
                                  File(coverImage!.path),
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: AppSpacing.xxs,
                                right: AppSpacing.xxs,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      coverImage = null;
                                    });
                                  },
                                  child: CircleAvatar(
                                    radius: AppSizes.d11,
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.surface,
                                    child: Icon(
                                      Icons.close,
                                      size: AppSizes.d14,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                SizedBox(height: AppSpacing.md),

                // Additional supply images selector
                InkWell(
                  onTap: pickSupplyImages,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Container(
                    width: double.infinity,
                    height: AppSizes.d115,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          color: Theme.of(context).colorScheme.secondary,
                          size: AppSizes.d27,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          'listing.addSupplyImages'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                                fontSize: AppTextStyles.fsSmall,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: AppSpacing.md),

                // Additional images thumbnails
                SizedBox(
                  height: AppSizes.d75,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: supplyImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: AppSizes.d85,
                        margin: EdgeInsets.only(right: AppSpacing.sm),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppRadius.fieldSmall,
                              ),
                              child: Image.file(
                                File(supplyImages[index].path),
                                width: AppSizes.d85,
                                height: AppSizes.d75,
                                fit: BoxFit.cover,
                              ),
                            ),

                            Positioned(
                              top: AppSpacing.xxs,
                              right: AppSpacing.xxs,
                              child: GestureDetector(
                                onTap: () => removeSupplyImage(index),
                                child: CircleAvatar(
                                  radius: AppSizes.d11,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.surface,
                                  child: Icon(
                                    Icons.close,
                                    size: AppSizes.d14,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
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
            ),
          ),
        ),

        // Back and Publish buttons
        Row(
          children: [
            Expanded(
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
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ConfimPublication(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Theme.of(context).colorScheme.onSecondary,
                  minimumSize: Size(
                    AppSizes.zero,
                    AppSizes.formActionButtonHeight,
                  ),
                ),
                child: Text('listing.publish'.tr()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
