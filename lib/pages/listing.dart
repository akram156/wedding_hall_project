import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/navigation/app_routes.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_in_page.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_up_page.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/favourites/providers/favourites_provider.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/listings/widgets/empty_listings_state.dart';
import 'package:wedding_hall_project/pages/publishHall.dart';
import 'package:wedding_hall_project/pages/publishSupply.dart';
import 'package:wedding_hall_project/widgets/listing_card.dart';

class Listing extends StatefulWidget {
  const Listing({super.key});

  @override
  State<Listing> createState() => _ListingState();
}

class _ListingState extends State<Listing> {
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshListings();
    });
  }

  Future<void> _refreshListings() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final ownerId = auth.currentUser?.id;
    if (ownerId == null || !auth.isProvider) return;
    await context.read<ListingsProvider>().loadProviderListings(ownerId);
  }

  void _selectTab(int index) {
    if (currentPage == index) return;
    setState(() => currentPage = index);
  }

  void _openDetails(ListingModel item) {
    Navigator.of(context).pushNamed(AppRoutes.listingDetails, arguments: item);
  }

  Future<void> _openEditor(ListingModel item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => item.type == ListingType.hall
            ? PublishHall(existingListing: item)
            : PublishSupply(existingListing: item),
      ),
    );
    await _refreshListings();
  }

  Future<void> _confirmAndDelete(ListingModel item) async {
    final lang = context.locale.languageCode;
    final title = item.localizedTitle(lang);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text('myListings.deleteTitle'.tr()),
          content: Text(
            'myListings.deleteMessage'.tr(namedArgs: {'title': title}),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('myListings.deleteCancel'.tr()),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: colorScheme.error),
              child: Text('myListings.deleteConfirm'.tr()),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    final ownerId = context.read<AuthProvider>().currentUser?.id;
    await context.read<ListingsProvider>().deleteListing(
      item.id,
      ownerId: ownerId,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('myListings.deletedSuccess'.tr())),
    );
  }

  Widget _listingContent(BuildContext context) {
    final listings = context.watch<ListingsProvider>();
    final favourites = context.watch<FavouritesProvider>();
    final isHallTab = currentPage == 0;
    final items = isHallTab
        ? listings.providerHalls
        : listings.providerSupplies;

    if (listings.isLoadingProvider && items.isEmpty) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshListings,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: EmptyListingsState(
                title: isHallTab
                    ? 'listings.noHallsTitle'.tr()
                    : 'listings.noSuppliesTitle'.tr(),
                subtitle: isHallTab
                    ? 'listings.noHallsSubtitle'.tr()
                    : 'listings.noSuppliesSubtitle'.tr(),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshListings,
      child: ListView.separated(
        key: ValueKey(currentPage),
        physics: const AlwaysScrollableScrollPhysics(),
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
            onEdit: () => _openEditor(item),
            onDelete: () => _confirmAndDelete(item),
            onTap: () => _openDetails(item),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final auth = context.watch<AuthProvider>();
    final isProvider = auth.isLoggedIn && auth.isProvider;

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
          'listing.myListings'.tr(),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.primary,
            fontSize: AppTextStyles.fsAppBarLarge,
            fontWeight: AppTextStyles.weightBold,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        top: false,
        child: isProvider
          ? Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.s20),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      height: AppSizes.d48,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _selectTab(0),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              child: Container(
                                margin: const EdgeInsetsDirectional.all(
                                  AppSpacing.xxs,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: currentPage == 0
                                      ? colorScheme.surfaceContainerHighest
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  'listing.halls'.tr(),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.primary,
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
                            child: InkWell(
                              onTap: () => _selectTab(1),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              child: Container(
                                margin: const EdgeInsetsDirectional.all(
                                  AppSpacing.xxs,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: currentPage == 1
                                      ? colorScheme.surfaceContainerHighest
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  'listing.supplies'.tr(),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.primary,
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
                  const SizedBox(height: AppSpacing.s30),
                  Expanded(child: _listingContent(context)),
                ],
              ),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.s20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EmptyListingsState(
                      title: 'myListings.providerOnlyTitle'.tr(),
                      subtitle: 'myListings.providerOnlySubtitle'.tr(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (signInContext) => SignInPage(
                              authProvider: auth,
                              onSignedIn: () =>
                                  Navigator.of(signInContext).pop(),
                              onSignUpTap: () {
                                Navigator.of(signInContext).pushReplacement<
                                  void,
                                  void
                                >(
                                  MaterialPageRoute<void>(
                                    builder: (signUpContext) => SignUpPage(
                                      authProvider: auth,
                                      onRegistered: () =>
                                          Navigator.of(signUpContext).pop(),
                                      onSignInTap: () =>
                                          Navigator.of(signUpContext).pop(),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                      ),
                      child: Text('myListings.signInButton'.tr()),
                    ),
                  ],
                ),
              ),
            ),
      ),
      floatingActionButton: isProvider
          ? SpeedDial(
              icon: Icons.add,
              activeIcon: Icons.close,
              switchLabelPosition:
                  Directionality.of(context) == TextDirection.rtl,
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              overlayColor: colorScheme.scrim,
              overlayOpacity: 0.35,
              spacing: AppSpacing.md,
              spaceBetweenChildren: AppSpacing.sm,
              closeDialOnPop: true,
              children: [
                SpeedDialChild(
                  child: const Icon(Icons.storefront_rounded),
                  backgroundColor: colorScheme.surface,
                  foregroundColor: colorScheme.primary,
                  shape: const CircleBorder(),
                  label: 'listing.newHall'.tr(),
                  labelBackgroundColor: colorScheme.surface,
                  labelStyle: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: AppTextStyles.fsLabel,
                    fontWeight: AppTextStyles.weightBold,
                    color: colorScheme.primary,
                  ),
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const PublishHall(),
                      ),
                    );
                  },
                ),
                SpeedDialChild(
                  child: const Icon(Icons.chair),
                  backgroundColor: colorScheme.surface,
                  foregroundColor: colorScheme.primary,
                  shape: const CircleBorder(),
                  label: 'listing.newSupply'.tr(),
                  labelBackgroundColor: colorScheme.surface,
                  labelStyle: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: AppTextStyles.fsLabel,
                    fontWeight: AppTextStyles.weightBold,
                    color: colorScheme.primary,
                  ),
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const PublishSupply(),
                      ),
                    );
                  },
                ),
              ],
            )
          : null,
    );
  }
}
