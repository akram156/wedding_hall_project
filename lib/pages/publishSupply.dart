import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:wedding_hall_project/widget/firstPublishSupply.dart';
import 'package:wedding_hall_project/widget/secondPublishSupply.dart';

class PublishSupply extends StatefulWidget {
  PublishSupply({super.key});

  @override
  State<PublishSupply> createState() => _PublishSupplyState();
}

class _PublishSupplyState extends State<PublishSupply> {
  int currentPublishSupplyPage = 0;
  void nextPage() {
    setState(() {
      currentPublishSupplyPage++;
    });
  }

  void previousPage() {
    if (currentPublishSupplyPage > 0) {
      setState(() {
        currentPublishSupplyPage--;
      });
    }
  }

  late List<Widget> PublishSupplyPage;
  @override
  void initState() {
    PublishSupplyPage = [
      Firstpublishsupply(onNext: nextPage),
      SecondPublishSupply(onBack: previousPage),
    ];
  }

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

        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),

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
            image: AssetImage(
              Theme.of(context).brightness == Brightness.dark
                  ? 'assets/images/floral_bg_dark.png'
                  : 'assets/images/floral_bg_light.png',
            ),
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s20),
          child: Column(
            spacing: AppSpacing.lg,
            children: [
              Container(
                margin: EdgeInsets.symmetric(
                  horizontal: AppSpacing.s0,
                  vertical: AppSpacing.sm,
                ),
                width: double.infinity,
                child: Row(
                  spacing: AppSpacing.s5,
                  children: [
                    Expanded(
                      child: Container(
                        height: AppSizes.d2,
                        decoration: BoxDecoration(
                          color: currentPublishSupplyPage >= 0
                              ? Theme.of(context).colorScheme.secondary
                              : Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: AppSizes.d2,
                        decoration: BoxDecoration(
                          color: currentPublishSupplyPage >= 1
                              ? Theme.of(context).colorScheme.secondary
                              : Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: PublishSupplyPage[currentPublishSupplyPage]),
            ],
          ),
        ),
      ),
    );
  }
}
