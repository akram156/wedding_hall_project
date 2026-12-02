import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/navigation/app_routes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:wedding_hall_project/features/favourites/providers/favourites_provider.dart';
import 'package:wedding_hall_project/features/listings/widgets/empty_listings_state.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/widgets/listing_card.dart';
import 'package:wedding_hall_project/pages/publishHall.dart';
import 'package:wedding_hall_project/pages/publishSupply.dart';

class Listing extends StatefulWidget {
  Listing({super.key});

  @override
  State<Listing> createState() => _ListingState();
}

class _ListingState extends State<Listing> {
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ListingsProvider>().loadHalls();
    });
  }

  void _selectTab(int index) {
    if (currentPage == index) return;
    setState(() => currentPage = index);
    final listings = context.read<ListingsProvider>();
    if (index == 0 && listings.halls.isEmpty && !listings.isLoadingHalls) {
      listings.loadHalls();
    } else if (index == 1 &&
        listings.supplies.isEmpty &&
        !listings.isLoadingSupplies) {
      listings.loadSupplies();
    }
  }

  void _openDetails(ListingModel item) {
    Navigator.of(context).pushNamed(AppRoutes.listingDetails, arguments: item);
  }

  Widget _listingContent(BuildContext context) {
    final listings = context.watch<ListingsProvider>();
    final favourites = context.watch<FavouritesProvider>();
    final isHallTab = currentPage == 0;
    final items = isHallTab ? listings.halls : listings.supplies;
    final isLoading = isHallTab
        ? listings.isLoadingHalls
        : listings.isLoadingSupplies;

    if (isLoading && items.isEmpty) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }
    if (items.isEmpty) {
      return EmptyListingsState(
        title: isHallTab
            ? 'listings.noHallsTitle'.tr()
            : 'listings.noSuppliesTitle'.tr(),
        subtitle: isHallTab
            ? 'listings.noHallsSubtitle'.tr()
            : 'listings.noSuppliesSubtitle'.tr(),
      );
    }

    return ListView.separated(
      key: ValueKey(currentPage),
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.xl,
      ),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, index) {
        final item = items[index];
        return ListingCard(
          listing: item,
          isFavourite: favourites.isFavourite(item),
          onFavouriteToggle: () => favourites.toggleFavourite(item),
          onTap: () => _openDetails(item),
        );
      },
    );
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
          onPressed: () => Navigator.of(context).maybePop(),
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
                          _selectTab(0);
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
                          _selectTab(1);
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
            Expanded(child: _listingContent(context)),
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
  final navigator = Navigator.of(context);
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      disabledBackgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      disabledForegroundColor: Theme.of(
                        context,
                      ).colorScheme.onSurface,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                        width: AppSizes.borderThin,
                      ),
                    ),
                    onPressed: selectedOption == null
                        ? null
                        : () {
                            final selected = selectedOption;
                            Navigator.of(context).pop();
                            selected == 1
                                ? navigator.push(
                                    MaterialPageRoute(
                                      builder: (context) => PublishHall(),
                                    ),
                                  )
                                : navigator.push(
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
