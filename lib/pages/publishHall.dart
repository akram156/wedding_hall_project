import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/pages/confirmPublication.dart';
import 'package:wedding_hall_project/widget/firstPublishHall.dart';
import 'package:wedding_hall_project/widget/publish_form_support.dart';
import 'package:wedding_hall_project/widget/secondPublishHall.dart';
import 'package:wedding_hall_project/widget/thirdPublishHall.dart';

class PublishHall extends StatefulWidget {
  const PublishHall({super.key, this.existingListing});

  final ListingModel? existingListing;

  @override
  State<PublishHall> createState() => _PublishHallState();
}

class _PublishHallState extends State<PublishHall> {
  int _currentStep = 0;
  late final PublishListingDraft _draft;

  @override
  void initState() {
    super.initState();
    final defaultPhone = context.read<AuthProvider>().currentUser?.phone;
    _draft = PublishListingDraft(
      existing: widget.existingListing,
      defaultPhone: defaultPhone,
    );
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    }
  }

  void _previousPage() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _submit() async {
    final listings = context.read<ListingsProvider>();
    final auth = context.read<AuthProvider>();
    final existing = widget.existingListing;

    final wilaya = _draft.selectedWilaya;
    final commune = _draft.selectedCommune;
    final title = _draft.titleController.text.trim();
    final baseDesc = _draft.descriptionController.text.trim();
    final notes = _draft.notesController.text.trim();
    final description = notes.isEmpty ? baseDesc : '$baseDesc\n\n$notes';
    final price = int.tryParse(_draft.priceController.text.trim()) ?? 0;
    final capacity = int.tryParse(_draft.capacityController.text.trim());
    final phone = _draft.phoneController.text.trim();
    final addressEn =
        '${commune?.nameEn ?? existing?.communeEn ?? ''}, ${wilaya?.nameEn ?? existing?.wilayaEn ?? ''}';
    final addressAr =
        '${commune?.nameAr ?? existing?.communeAr ?? ''}, ${wilaya?.nameAr ?? existing?.wilayaAr ?? ''}';

    final model = ListingModel(
      id: existing?.id ?? 'hall-${DateTime.now().millisecondsSinceEpoch}',
      type: ListingType.hall,
      titleEn: title,
      titleAr: title,
      wilayaEn: wilaya?.nameEn ?? existing?.wilayaEn ?? 'Algiers',
      wilayaAr: wilaya?.nameAr ?? existing?.wilayaAr ?? 'الجزائر',
      communeEn: commune?.nameEn ?? existing?.communeEn ?? '',
      communeAr: commune?.nameAr ?? existing?.communeAr ?? '',
      addressEn: addressEn,
      addressAr: addressAr,
      priceDz: price,
      imageAssets: _draft.existingImageAssets.isNotEmpty
          ? _draft.existingImageAssets
          : const ['assets/images/sample_hall.png'],
      memoryImages: _draft.allMemoryImages,
      descriptionEn: description,
      descriptionAr: description,
      phone: phone,
      whatsapp: phone,
      guestCapacity: capacity,
      features: _draft.selectedFeatureKeys.toList(),
      bookedDates: existing?.bookedDates ?? const [],
      availableDates: _draft.expandAvailableDates(),
      isFeatured: existing?.isFeatured ?? false,
      ownerId: existing?.ownerId ?? auth.currentUser?.id ?? 'provider_001',
    );

    final saved = existing != null
        ? await listings.updateListing(model)
        : await listings.createListing(model);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ConfimPublication(listing: saved),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = widget.existingListing != null;

    final steps = <Widget>[
      Firstpublishhall(draft: _draft, onNext: _nextPage),
      Secondpublishhall(
        draft: _draft,
        onBack: _previousPage,
        onNext: _nextPage,
      ),
      Thirdpublishhall(
        draft: _draft,
        onBack: _previousPage,
        onSubmit: _submit,
        isEditing: isEditing,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: AppSizes.appBarElevation,
        shadowColor: colorScheme.onSurface.withValues(
          alpha: AppOpacity.appBarShadow,
        ),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
        ),
        title: Text(
          isEditing ? 'listing.editTitle'.tr() : 'listing.publishTitle'.tr(),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.primary,
            fontSize: AppTextStyles.fsAppBarLarge,
            fontWeight: AppTextStyles.weightBold,
          ),
        ),
        centerTitle: false,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              theme.brightness == Brightness.dark
                  ? 'assets/images/floral_bg_dark.png'
                  : 'assets/images/floral_bg_light.png',
            ),
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.s20),
          child: Column(
            spacing: AppSpacing.lg,
            children: [
              Container(
                margin: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.s0,
                  vertical: AppSpacing.sm,
                ),
                width: double.infinity,
                child: Row(
                  spacing: AppSpacing.s5,
                  children: List.generate(3, (index) {
                    return Expanded(
                      child: Container(
                        height: AppSizes.d2,
                        color: _currentStep >= index
                            ? colorScheme.secondary
                            : colorScheme.surfaceContainerHighest,
                      ),
                    );
                  }),
                ),
              ),
              Expanded(child: steps[_currentStep]),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
