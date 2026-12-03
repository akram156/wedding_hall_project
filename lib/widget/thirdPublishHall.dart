import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/widget/publish_form_support.dart';

class Thirdpublishhall extends StatefulWidget {
  const Thirdpublishhall({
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
  State<Thirdpublishhall> createState() => _ThirdpublishhallState();
}

class _ThirdpublishhallState extends State<Thirdpublishhall> {
  final ImagePicker _picker = ImagePicker();
  bool _isSubmitting = false;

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

  Future<void> _pickHallImages() async {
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

  void _removeHallImage(int index) {
    setState(() {
      widget.draft.extraBytes.removeAt(index);
    });
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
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
    final hasExistingAsset =
        widget.draft.coverBytes == null &&
        widget.draft.existingImageAssets.isNotEmpty;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: _pickCoverImage,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Container(
                    width: double.infinity,
                    height: AppSizes.d110,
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
                                size: AppSizes.d28,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'listing.addCoverImage'.tr(),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.secondary,
                                  fontSize: AppTextStyles.fsLabel,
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
                                        widget.draft.existingImageAssets.first,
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
                const SizedBox(height: AppSpacing.s15),
                InkWell(
                  onTap: _pickHallImages,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Container(
                    width: double.infinity,
                    height: AppSizes.d48,
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: colorScheme.outline),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          color: colorScheme.secondary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'listing.addHallImages'.tr(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.secondary,
                            fontSize: AppTextStyles.fsLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.draft.extraBytes.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s15),
                  SizedBox(
                    height: AppSizes.d75,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.draft.extraBytes.length,
                      itemBuilder: (context, index) {
                        return Container(
                          width: AppSizes.d85,
                          margin: const EdgeInsetsDirectional.only(
                            end: AppSpacing.s10,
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
                                  onTap: () => _removeHallImage(index),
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
                const SizedBox(height: AppSpacing.s20),
                Text(
                  'listing.addAdditionalNotes'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: AppTextStyles.fsLabel,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: widget.draft.notesController,
                  maxLines: 4,
                  decoration: PublishFormHelpers.fieldDecoration(
                    context,
                    hint: 'listing.notesHint'.tr(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s15),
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
