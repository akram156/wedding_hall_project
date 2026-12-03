import 'package:circle_nav_bar/circle_nav_bar.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/navigation/app_routes.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_in_page.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_up_page.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/favourites/pages/favourite_page.dart';
import 'package:wedding_hall_project/features/favourites/providers/favourites_provider.dart';
import 'package:wedding_hall_project/features/home/pages/home_page.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/pages/halls_listing_page.dart';
import 'package:wedding_hall_project/features/listings/pages/supplies_listing_page.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/profile/pages/profile_page.dart';

class ContainerPage extends StatefulWidget {
  const ContainerPage({super.key});

  @override
  State<ContainerPage> createState() => _ContainerPageState();
}

class _ContainerPageState extends State<ContainerPage> {
  static const int _hallsTab = 0;
  static const int _suppliesTab = 1;
  static const int _homeTab = 2;
  static const int _favouritesTab = 3;

  int currentPage = _homeTab;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpToTab(int index) {
    if (index == currentPage) return;
    setState(() => currentPage = index);
    _pageController.jumpToPage(index);
  }

  void _openListing(ListingModel listing) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.listingDetails, arguments: listing);
  }

  void _openMyListings() {
    Navigator.of(context).pushNamed(AppRoutes.myListings);
  }

  void _finishAuthentication(BuildContext routeContext) {
    Navigator.of(routeContext).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const ContainerPage()),
      (_) => false,
    );
  }

  void _openAuth(BuildContext context, {required bool showSignUp}) {
    final auth = context.read<AuthProvider>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => showSignUp
            ? SignUpPage(
                authProvider: auth,
                onBack: () => Navigator.of(routeContext).maybePop(),
                onRegistered: () => _finishAuthentication(routeContext),
                onSignInTap: () =>
                    _replaceAuth(routeContext, showSignUp: false),
              )
            : SignInPage(
                authProvider: auth,
                onBack: () => Navigator.of(routeContext).maybePop(),
                onSignedIn: () => _finishAuthentication(routeContext),
                onSignUpTap: () => _replaceAuth(routeContext, showSignUp: true),
              ),
      ),
    );
  }

  void _replaceAuth(BuildContext routeContext, {required bool showSignUp}) {
    final auth = routeContext.read<AuthProvider>();
    Navigator.of(routeContext).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (nextContext) => showSignUp
            ? SignUpPage(
                authProvider: auth,
                onBack: () => Navigator.of(nextContext).maybePop(),
                onRegistered: () => _finishAuthentication(nextContext),
                onSignInTap: () => _replaceAuth(nextContext, showSignUp: false),
              )
            : SignInPage(
                authProvider: auth,
                onBack: () => Navigator.of(nextContext).maybePop(),
                onSignedIn: () => _finishAuthentication(nextContext),
                onSignUpTap: () => _replaceAuth(nextContext, showSignUp: true),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final auth = context.watch<AuthProvider>();
    final favourites = context.watch<FavouritesProvider>();
    final listings = context.read<ListingsProvider>();

    final pages = <Widget>[
      HallsListingPage(
        listingsProvider: listings,
        showBackButton: false,
        onListingTap: _openListing,
        isFavourite: favourites.isFavourite,
        onFavouriteToggle: favourites.toggleFavourite,
      ),
      SuppliesListingPage(
        listingsProvider: listings,
        showBackButton: false,
        onListingTap: _openListing,
        isFavourite: favourites.isFavourite,
        onFavouriteToggle: favourites.toggleFavourite,
      ),
      HomePage(
        listingsProvider: listings,
        showMyListingsCard: auth.isProvider,
        onOpenMyListings: _openMyListings,
        onSeeAllHalls: () => _jumpToTab(_hallsTab),
        onSeeAllSupplies: () => _jumpToTab(_suppliesTab),
        onListingTap: _openListing,
        isFavourite: favourites.isFavourite,
        onFavouriteToggle: favourites.toggleFavourite,
      ),
      FavouritePage(favouritesProvider: favourites, onListingTap: _openListing),
      ProfilePage(
        authProvider: auth,
        showBackButton: false,
        onCreateAccountTap: () => _openAuth(context, showSignUp: true),
        onSignInTap: () => _openAuth(context, showSignUp: false),
        onOpenMyListings: _openMyListings,
        onGoToFavourites: () => _jumpToTab(_favouritesTab),
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: pages,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CircleNavBar(
          activeIndex: currentPage,
          onTap: _jumpToTab,
          height: AppSizes.bottomNavHeight,
          circleWidth: AppSizes.bottomNavHeight - AppSpacing.md,
          color:
              theme.bottomNavigationBarTheme.backgroundColor ??
              theme.scaffoldBackgroundColor,
          circleColor: colorScheme.primary,
          cornerRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadius.xs),
            topRight: Radius.circular(AppRadius.xs),
            bottomRight: Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(AppRadius.lg),
          ),
          shadowColor: colorScheme.primary.withAlpha(60),
          circleShadowColor: colorScheme.primary.withAlpha(100),
          elevation: AppSizes.appBarElevation,
          activeIcons: [
            Icon(
              Icons.storefront_rounded,
              color: colorScheme.onPrimary,
              size: AppSizes.iconLg,
            ),
            Icon(
              Icons.chair,
              color: colorScheme.onPrimary,
              size: AppSizes.iconLg,
            ),
            Icon(
              Icons.home_rounded,
              color: colorScheme.onPrimary,
              size: AppSizes.iconLg,
            ),
            Icon(
              Icons.favorite,
              color: colorScheme.onPrimary,
              size: AppSizes.iconLg,
            ),
            Icon(
              Icons.account_circle,
              color: colorScheme.onPrimary,
              size: AppSizes.iconLg,
            ),
          ],
          inactiveIcons: [
            Icon(
              Icons.storefront_rounded,
              color: colorScheme.secondary,
              size: AppSizes.iconMd,
            ),
            Icon(
              Icons.chair,
              color: colorScheme.secondary,
              size: AppSizes.iconMd,
            ),
            Icon(
              Icons.home_rounded,
              color: colorScheme.secondary,
              size: AppSizes.iconMd,
            ),
            Icon(
              Icons.favorite,
              color: colorScheme.secondary,
              size: AppSizes.iconMd,
            ),
            Icon(
              Icons.account_circle,
              color: colorScheme.secondary,
              size: AppSizes.iconMd,
            ),
          ],
          levels: [
            'nav.halls'.tr(),
            'nav.supplies'.tr(),
            'nav.home'.tr(),
            'nav.favourite'.tr(),
            'nav.profile'.tr(),
          ],
          activeLevelsStyle: TextStyle(
            fontSize: AppTextStyles.fsLabel,
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
            inactiveLevelsStyle: TextStyle(
              fontSize: AppTextStyles.fsSmall,
              color: colorScheme.onSurface.withValues(alpha: 0),
            ),
          ),
        ),
      ),
    );
  }
}
