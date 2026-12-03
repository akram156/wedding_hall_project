import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/listings/models/algeria_locations.dart';
import 'package:wedding_hall_project/widget/publish_form_support.dart';

class Firstpublishhall extends StatefulWidget {
  const Firstpublishhall({
    super.key,
    required this.draft,
    required this.onNext,
  });

  final PublishListingDraft draft;
  final VoidCallback onNext;

  @override
  State<Firstpublishhall> createState() => _FirstpublishhallState();
}

class _FirstpublishhallState extends State<Firstpublishhall> {
  final _formKey = GlobalKey<FormState>();

  void _handleNext() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.locale.languageCode;
    final communes = widget.draft.selectedWilaya?.communes ?? const <AlgeriaCommune>[];

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('listing.title'.tr()),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: widget.draft.titleController,
                    textInputAction: TextInputAction.next,
                    validator: PublishFormHelpers.validateRequired,
                    decoration: PublishFormHelpers.fieldDecoration(
                      context,
                      hint: 'listing.hallTitleHint'.tr(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  Text('listing.wilaya'.tr()),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<AlgeriaLocation>(
                    initialValue: widget.draft.selectedWilaya,
                    isExpanded: true,
                    validator: (value) =>
                        value == null ? 'listing.validation.required'.tr() : null,
                    decoration: PublishFormHelpers.fieldDecoration(
                      context,
                      hint: 'listing.wilayaHint'.tr(),
                    ),
                    items: AlgeriaLocations.wilayas
                        .map(
                          (wilaya) => DropdownMenuItem<AlgeriaLocation>(
                            value: wilaya,
                            child: Text(wilaya.localizedName(lang)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        widget.draft.selectedWilaya = value;
                        widget.draft.selectedCommune = null;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  Text('listing.city'.tr()),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<AlgeriaCommune>(
                    key: ValueKey(widget.draft.selectedWilaya?.code ?? 'none'),
                    initialValue: widget.draft.selectedCommune,
                    isExpanded: true,
                    validator: (value) =>
                        value == null ? 'listing.validation.required'.tr() : null,
                    decoration: PublishFormHelpers.fieldDecoration(
                      context,
                      hint: 'listing.cityHint'.tr(),
                    ),
                    items: communes
                        .map(
                          (commune) => DropdownMenuItem<AlgeriaCommune>(
                            value: commune,
                            child: Text(commune.localizedName(lang)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        widget.draft.selectedCommune = value;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  Text('listing.capacity'.tr()),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: widget.draft.capacityController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: PublishFormHelpers.validatePositiveInt,
                    decoration: PublishFormHelpers.fieldDecoration(
                      context,
                      hint: 'listing.hallCapacityHint'.tr(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  Text('listing.description'.tr()),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: widget.draft.descriptionController,
                    maxLines: 4,
                    validator: PublishFormHelpers.validateRequired,
                    decoration: PublishFormHelpers.fieldDecoration(
                      context,
                      hint: 'listing.hallDescriptionHint'.tr(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ElevatedButton(
          onPressed: _handleNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            minimumSize: const Size(
              double.infinity,
              AppSizes.publicationButtonHeight,
            ),
          ),
          child: Text('listing.next'.tr()),
        ),
      ],
    );
  }
}
