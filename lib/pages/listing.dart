import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:wedding_hall_project/pages/publishHall.dart';
import 'package:wedding_hall_project/pages/publishSupply.dart';
import 'package:wedding_hall_project/widget/card.dart';
import 'package:wedding_hall_project/widget/hallsListing.dart';
import 'package:wedding_hall_project/widget/suppliesListing.dart';

class Listing extends StatefulWidget {
  Listing({super.key});

  @override
  State<Listing> createState() => _ListingState();
}

class _ListingState extends State<Listing> {
  int currentPage = 0;
  List<Widget> pages = [Hallslisting(), Supplieslisting()];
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
          onPressed: () {},
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),

        title: Text(
          'listing.myListings'.tr(),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontSize: AppTextStyles.fsAppBarLarge,
            fontWeight: AppTextStyles.weightBold,
          ),
        ),

        centerTitle: false,
      ),
      body: Padding(
        padding: EdgeInsets.all(AppSpacing.s20),
        child: Column(
          children: [
            Center(
              child: Container(
                height: AppSizes.d44,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            currentPage = 0;
                          });
                        },
                        child: Container(
                          margin: EdgeInsets.all(AppSpacing.xxs),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: currentPage == 0
                                ? Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'listing.halls'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: AppTextStyles.fsLabel,
                                  fontWeight: currentPage == 0
                                      ? AppTextStyles.weightBold
                                      : AppTextStyles.weightRegular,
                                ),
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            currentPage = 1;
                          });
                        },
                        child: Container(
                          margin: EdgeInsets.all(AppSpacing.xxs),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: currentPage == 1
                                ? Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'listing.supplies'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: AppTextStyles.fsLabel,
                                  fontWeight: currentPage == 1
                                      ? AppTextStyles.weightBold
                                      : AppTextStyles.weightRegular,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.s30),
            Expanded(child: pages[currentPage]),
          ],
        ),
      ),
      floatingActionButton: Container(
        // margin: EdgeInsets.all(AppSpacing.s20),
        child: FloatingActionButton(
          onPressed: () {
            showAddListingDialog(context);
          },
          backgroundColor: Theme.of(context).colorScheme.primary,
          shape: CircleBorder(),
          child: Icon(
            Icons.add,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

void showAddListingDialog(BuildContext context) {
  int? selectedOption;

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            backgroundColor: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'listing.whatToAdd'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontSize: AppTextStyles.fsBodyLg,
                      fontWeight: AppTextStyles.weightBold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),

                  SizedBox(height: AppSpacing.s18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildOption(
                        context: context,
                        icon: Icons.home_work_outlined,
                        title: 'listing.newHall'.tr(),
                        isSelected: selectedOption == 1,
                        onTap: () {
                          setState(() {
                            selectedOption = 1;
                          });
                        },
                      ),

                      _buildOption(
                        context: context,
                        icon: Icons.chair_outlined,
                        title: 'listing.newSupply'.tr(),
                        isSelected: selectedOption == 2,
                        onTap: () {
                          setState(() {
                            selectedOption = 2;
                          });
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.s15),

                  ElevatedButton(
                    onPressed: selectedOption == null
                        ? null
                        : () {
                            selectedOption == 1
                                ? Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PublishHall(),
                                    ),
                                  )
                                : Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PublishSupply(),
                                    ),
                                  );
                          },

                    child: Text('listing.continue'.tr()),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _buildOption({
  required BuildContext context,
  required IconData icon,
  required String title,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.fieldSmall),
    child: Container(
      width: AppSizes.d90,
      height: AppSizes.d108,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.fieldSmall),

        border: Border.all(
          color: isSelected
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          width: isSelected ? AppSizes.borderSelected : AppSizes.borderThin,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: AppSizes.d35,
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: AppTextStyles.fsLabel,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    ),
  );
}
