import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:wedding_hall_project/pages/listing.dart';

class ConfimPublication extends StatefulWidget {
  ConfimPublication({super.key});

  @override
  State<ConfimPublication> createState() => _ConfimPublicationState();
}

class _ConfimPublicationState extends State<ConfimPublication> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: AppSizes.appBarElevation,
        shadowColor: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: AppOpacity.appBarShadow),
        surfaceTintColor: Colors.transparent,

        title: Text(
          'listing.publishTitle'.tr(),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontSize: AppTextStyles.fsAppBarLarge,
            fontWeight: AppTextStyles.weightBold,
          ),
        ),

        centerTitle: false,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/floral_bg_light.png'),
            fit: BoxFit.cover,
          ),
        ),
        padding: EdgeInsets.all(AppSpacing.s20),
        child: Center(
          child: Column(
            spacing: AppSpacing.s20,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: AppSizes.d80,
                width: AppSizes.d80,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppRadius.pill),
                  ),
                ),
                child: Icon(
                  Icons.check,
                  color: Theme.of(context).colorScheme.primary,
                  size: AppSizes.d40,
                ),
              ),
              Text(
                'listing.publishedTitle'.tr(),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontSize: AppTextStyles.fs25,
                  fontWeight: AppTextStyles.weightBlack,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Text('listing.publicationSuccess'.tr()),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Listing()),
                  );
                },
                child: Text(
                  'listing.viewListing'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  minimumSize: Size(
                    double.infinity,
                    AppSizes.publicationButtonHeight,
                  ),
                ),
              ),
              Column(
                children: [
                  GestureDetector(
                    onTap: () {},
                    child: Text(
                      'listing.backToHome'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  Container(
                    width: AppSizes.d95,
                    height: AppSizes.d1,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
