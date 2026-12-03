import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/listings/models/algeria_locations.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';

/// Shared draft state and validation/styling helpers for Akram's Publish Hall & Supply flows.
class PublishListingDraft {
  PublishListingDraft({ListingModel? existing, String? defaultPhone}) {
    if (existing != null) {
      titleController.text = existing.titleEn;
      descriptionController.text = existing.descriptionEn;
      priceController.text = existing.priceDz.toString();
      phoneController.text = existing.phone;
      capacityController.text = existing.guestCapacity?.toString() ?? '';
      selectedWilaya = AlgeriaLocations.findByNameEn(existing.wilayaEn);
      if (selectedWilaya != null) {
        for (final commune in selectedWilaya!.communes) {
          if (commune.nameEn == existing.communeEn) {
            selectedCommune = commune;
            break;
          }
        }
      }
      selectedCategory = existing.supplyCategory;
      selectedFeatureKeys.addAll(existing.features);
      deliveryAvailable = existing.deliveryAvailable;
      existingImageAssets = List<String>.from(existing.imageAssets);
      if (existing.memoryImages.isNotEmpty) {
        coverBytes = existing.memoryImages.first;
        if (existing.memoryImages.length > 1) {
          extraBytes.addAll(existing.memoryImages.skip(1));
        }
      }
      if (existing.availableDates.isNotEmpty) {
        final sorted = List<DateTime>.from(existing.availableDates)..sort();
        availabilityRange = DateTimeRange(
          start: sorted.first,
          end: sorted.last,
        );
      }
    } else if (defaultPhone != null && defaultPhone.isNotEmpty) {
      phoneController.text = defaultPhone;
    }
  }

  final TextEditingController titleController = TextEditingController();
  final TextEditingController capacityController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController unitsController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  AlgeriaLocation? selectedWilaya;
  AlgeriaCommune? selectedCommune;
  SupplyCategory? selectedCategory;
  final Set<String> selectedFeatureKeys = <String>{};
  int numberOfRooms = 1;
  DateTimeRange? availabilityRange;
  String? selectedUnit;
  bool deliveryAvailable = false;

  Uint8List? coverBytes;
  final List<Uint8List> extraBytes = <Uint8List>[];
  List<String> existingImageAssets = <String>[];

  List<Uint8List> get allMemoryImages => <Uint8List>[
    ?coverBytes,
    ...extraBytes,
  ];

  bool get hasAnyImage =>
      coverBytes != null ||
      extraBytes.isNotEmpty ||
      existingImageAssets.isNotEmpty;

  List<DateTime> expandAvailableDates() {
    final range = availabilityRange;
    if (range == null) return const [];
    final dates = <DateTime>[];
    var current = DateTime(
      range.start.year,
      range.start.month,
      range.start.day,
    );
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    while (!current.isAfter(end) && dates.length < 60) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    return dates;
  }

  void dispose() {
    titleController.dispose();
    capacityController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    unitsController.dispose();
    phoneController.dispose();
    notesController.dispose();
  }
}

class PublishFormHelpers {
  PublishFormHelpers._();

  static InputDecoration fieldDecoration(
    BuildContext context, {
    String? hint,
    String? prefixText,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final outlineBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide(
        color: colorScheme.outline,
        width: AppSizes.borderThin,
      ),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide(
        color: colorScheme.error,
        width: AppSizes.borderThin,
      ),
    );

    return InputDecoration(
      hoverColor: Colors.transparent,
      hintText: hint,
      prefixText: prefixText,
      suffixIcon: suffixIcon,
      hintStyle: theme.textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurface.withValues(alpha: AppOpacity.hint),
        fontSize: AppTextStyles.fsSmall,
      ),
      filled: true,
      fillColor: colorScheme.surface,
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.s14,
      ),
      border: outlineBorder,
      enabledBorder: outlineBorder,
      focusedBorder: outlineBorder.copyWith(
        borderSide: BorderSide(
          color: colorScheme.primary,
          width: AppSizes.borderThin,
        ),
      ),
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder,
    );
  }

  static String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'listing.validation.required'.tr();
    }
    return null;
  }

  static String? validatePositiveInt(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'listing.validation.required'.tr();
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'listing.validation.invalidNumber'.tr();
    }
    return null;
  }

  static String? validateAlgerianPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'listing.validation.required'.tr();
    }
    final normalized = value.replaceAll(RegExp(r'[\s\-()]'), '');
    final validLocal = RegExp(r'^0[567]\d{8}$').hasMatch(normalized);
    final validIntl = RegExp(r'^\+213[567]\d{8}$').hasMatch(normalized);
    if (!validLocal && !validIntl) {
      return 'listing.validation.invalidPhone'.tr();
    }
    return null;
  }
}
