import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/navigation/app_routes.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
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
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        switchLabelPosition: Directionality.of(context) == TextDirection.rtl,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        overlayColor: Theme.of(context).colorScheme.scrim,
        overlayOpacity: 0.35,
        spacing: AppSpacing.md,
        spaceBetweenChildren: AppSpacing.sm,
        closeDialOnPop: true,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.storefront_rounded),
            backgroundColor: Theme.of(context).colorScheme.surface,
            foregroundColor: Theme.of(context).colorScheme.primary,
            shape: const CircleBorder(),
            label: 'listing.newHall'.tr(),
            labelBackgroundColor: Theme.of(context).colorScheme.surface,
            labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: AppTextStyles.fsLabel,
              fontWeight: AppTextStyles.weightBold,
              color: Theme.of(context).colorScheme.primary,
            ),
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => PublishHall()));
            },
          ),
          SpeedDialChild(
            child: const Icon(Icons.chair),
            backgroundColor: Theme.of(context).colorScheme.surface,
            foregroundColor: Theme.of(context).colorScheme.primary,
            shape: const CircleBorder(),
            label: 'listing.newSupply'.tr(),
            labelBackgroundColor: Theme.of(context).colorScheme.surface,
            labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: AppTextStyles.fsLabel,
              fontWeight: AppTextStyles.weightBold,
              color: Theme.of(context).colorScheme.primary,
            ),
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => PublishSupply()));
            },
          ),
        ],
      ),
    );
  }
}
