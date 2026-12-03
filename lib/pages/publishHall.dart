import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:wedding_hall_project/widget/firstPublishHall.dart';
import 'package:wedding_hall_project/widget/secondPublishHall.dart';
import 'package:wedding_hall_project/widget/thirdPublishHall.dart';

class PublishHall extends StatefulWidget {
  PublishHall({super.key});

  @override
  State<PublishHall> createState() => _PublishHallState();
}

class _PublishHallState extends State<PublishHall> {
  int currentPublishHallPage = 0;
  void nextPage() {
    setState(() {
      currentPublishHallPage++;
    });
  }

  void previousPage() {
    if (currentPublishHallPage > 0) {
      setState(() {
        currentPublishHallPage--;
      });
    }
  }

  late List<Widget> PublishHallPage;
  @override
  void initState() {
    PublishHallPage = [
      Firstpublishhall(onNext: nextPage),
      Secondpublishhall(onBack: previousPage, onNext: nextPage),
      Thirdpublishhall(onBack: previousPage),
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
                          color: currentPublishHallPage >= 0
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
                          color: currentPublishHallPage >= 1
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
                          color: currentPublishHallPage >= 2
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
              Expanded(child: PublishHallPage[currentPublishHallPage]),
            ],
          ),
        ),
      ),
    );
  }
}
