import 'dart:io';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wedding_hall_project/pages/confirmPublication.dart';

class Thirdpublishhall extends StatefulWidget {
  final VoidCallback onBack;

  Thirdpublishhall({super.key, required this.onBack});

  @override
  State<Thirdpublishhall> createState() => _ThirdpublishhallState();
}

class _ThirdpublishhallState extends State<Thirdpublishhall> {
  final ImagePicker picker = ImagePicker();

  XFile? coverImage;
  List<XFile> hallImages = [];

  final TextEditingController notesController = TextEditingController();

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

  // Select additional images (maximum 5)
  Future<void> pickHallImages() async {
    final remainingImages = 5 - hallImages.length;

    if (remainingImages <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('listing.maximumImagesAllowed'.tr())),
      );
      return;
    }

    final images = await picker.pickMultiImage(imageQuality: 80);

    if (images.isNotEmpty) {
      setState(() {
        hallImages.addAll(images.take(remainingImages));
      });

      if (images.length > remainingImages && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('listing.onlyFiveAdditionalImages'.tr())),
        );
      }
    }
  }

  void removeHallImage(int index) {
    setState(() {
      hallImages.removeAt(index);
    });
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Cover image
                InkWell(
                  onTap: pickCoverImage,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Container(
                    width: double.infinity,
                    height: AppSizes.d110,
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
                                size: AppSizes.d28,
                              ),
                              SizedBox(height: AppSpacing.sm),
                              Text(
                                'listing.addCoverImage'.tr(),
                                style: Theme.of(context).textTheme.bodyMedium!
                                    .copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondary,
                                      fontSize: AppTextStyles.fsLabel,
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
                                  fit: BoxFit.cover,
                                  width: double.infinity,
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

                SizedBox(height: AppSpacing.s15),

                // 2. Additional hall images
                InkWell(
                  onTap: pickHallImages,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Container(
                    width: double.infinity,
                    height: AppSizes.d48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'listing.addHallImages'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                                fontSize: AppTextStyles.fsLabel,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: AppSpacing.s15),

                // Selected image thumbnails
                SizedBox(
                  height: AppSizes.d75,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: hallImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: AppSizes.d85,
                        margin: EdgeInsets.only(right: AppSpacing.s10),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppRadius.fieldSmall,
                              ),
                              child: Image.file(
                                File(hallImages[index].path),
                                width: AppSizes.d85,
                                height: AppSizes.d75,
                                fit: BoxFit.cover,
                              ),
                            ),

                            // Remove image button
                            Positioned(
                              top: AppSpacing.xxs,
                              right: AppSpacing.xxs,
                              child: GestureDetector(
                                onTap: () => removeHallImage(index),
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

                SizedBox(height: AppSpacing.s20),

                // 3. Additional notes
                Text(
                  'listing.addAdditionalNotes'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: AppTextStyles.fsLabel,
                  ),
                ),

                SizedBox(height: AppSpacing.sm),

                TextField(
                  controller: notesController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hoverColor: Colors.transparent,
                    hintText: 'listing.notesHint'.tr(),
                    hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(
                        alpha: AppOpacity.hint,
                      ),
                      fontSize: AppTextStyles.fsSmall,
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    contentPadding: EdgeInsets.all(AppSpacing.s14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: AppSpacing.s15),

        // Bottom buttons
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
