import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/navigation/app_routes.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/pages/ContainerPage.dart';

class ConfimPublication extends StatefulWidget {
  const ConfimPublication({super.key, this.listing});

  final ListingModel? listing;

  @override
  State<ConfimPublication> createState() => _ConfimPublicationState();
}

class _ConfimPublicationState extends State<ConfimPublication> {
  void _handleViewListing() {
    if (widget.listing != null) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.listingDetails,
        arguments: widget.listing,
      );
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleBackToHome() {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const ContainerPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: AppSizes.appBarElevation,
        shadowColor: colorScheme.onSurface.withValues(
          alpha: AppOpacity.appBarShadow,
        ),
        surfaceTintColor: Colors.transparent,
        title: Text(
          'listing.publishTitle'.tr(),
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
        padding: const EdgeInsetsDirectional.all(AppSpacing.s20),
        child: SafeArea(
          top: false,
          child: Center(
          child: Column(
            spacing: AppSpacing.s20,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: AppSizes.d80,
                width: AppSizes.d80,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.pill),
                  ),
                ),
                child: Icon(
                  Icons.check,
                  color: colorScheme.primary,
                  size: AppSizes.d40,
                ),
              ),
              Text(
                'listing.publishedTitle'.tr(),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: AppTextStyles.fs25,
                  fontWeight: AppTextStyles.weightBlack,
                  color: colorScheme.primary,
                ),
              ),
              Text(
                'listing.publicationSuccess'.tr(),
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: _handleViewListing,
                style: TextButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  minimumSize: const Size(
                    double.infinity,
                    AppSizes.publicationButtonHeight,
                  ),
                ),
                child: Text(
                  'listing.viewListing'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: _handleBackToHome,
                child: Text(
                  'listing.backToHome'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
