import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/home/widgets/home_featured_section.dart';
import 'package:wedding_hall_project/features/home/widgets/home_hero_banner.dart';
import 'package:wedding_hall_project/features/home/widgets/home_my_listings_card.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/pages/hall_details_page.dart';
import 'package:wedding_hall_project/features/listings/pages/supply_details_page.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider_resolver.dart';

/// Main Home tab hosted inside `ContainerPage` (no `CircleNavBar` here).
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.listingsProvider,
    this.showMyListingsCard = true,
    this.onOpenMyListings,
    this.onSeeAllHalls,
    this.onSeeAllSupplies,
    this.onListingTap,
    this.isFavourite,
    this.onFavouriteToggle,
  });

  final ListingsProvider? listingsProvider;
  final bool showMyListingsCard;
  final VoidCallback? onOpenMyListings;
  final VoidCallback? onSeeAllHalls;
  final VoidCallback? onSeeAllSupplies;
  final ValueChanged<ListingModel>? onListingTap;
  final bool Function(ListingModel item)? isFavourite;
  final ValueChanged<ListingModel>? onFavouriteToggle;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ListingsProvider? _ownedProvider;
  ListingsProvider? _activeProvider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final resolved = maybeResolveListingsProvider(
      context,
      widget.listingsProvider,
    );
    if (resolved != null) {
      if (_activeProvider != resolved) {
        _activeProvider?.removeListener(_onChanged);
        _activeProvider = resolved;
        _activeProvider!.addListener(_onChanged);
        if (_activeProvider!.featuredHalls.isEmpty &&
            !_activeProvider!.isLoadingHome) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _activeProvider?.loadFeatured();
          });
        }
      }
    } else {
      _ownedProvider ??= ListingsProvider();
      if (_activeProvider != _ownedProvider) {
        _activeProvider?.removeListener(_onChanged);
        _activeProvider = _ownedProvider;
        _activeProvider!.addListener(_onChanged);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _activeProvider?.loadFeatured();
        });
      }
    }
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _activeProvider?.removeListener(_onChanged);
    _ownedProvider?.dispose();
    super.dispose();
  }

  void _handleListingTap(ListingModel item) {
    if (widget.onListingTap != null) {
      widget.onListingTap!(item);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => item.type == ListingType.hall
            ? HallDetailsPage(
                listing: item,
                isFavourite: widget.isFavourite?.call(item) ?? false,
                onFavouriteToggle: widget.onFavouriteToggle == null
                    ? null
                    : () => widget.onFavouriteToggle!(item),
              )
            : SupplyDetailsPage(
                listing: item,
                isFavourite: widget.isFavourite?.call(item) ?? false,
                onFavouriteToggle: widget.onFavouriteToggle == null
                    ? null
                    : () => widget.onFavouriteToggle!(item),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = _activeProvider!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => provider.loadFeatured(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenH,
                  vertical: AppSpacing.sm,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Image.asset(
                    isDark
                        ? 'assets/images/afrah_wordmark_dark.png'
                        : 'assets/images/afrah_wordmark.png',
                    height: AppSizes.iconLg + AppSpacing.xs,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const HomeHeroBanner(),
              Padding(
                padding: AppSpacing.screenPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.showMyListingsCard) ...[
                      HomeMyListingsCard(onTap: widget.onOpenMyListings),
                      const SizedBox(height: AppSpacing.sectionGap),
                    ],
                    if (provider.isLoadingHome &&
                        provider.featuredHalls.isEmpty &&
                        provider.featuredSupplies.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else ...[
                      HomeFeaturedSection(
                        title: 'home.featuredHalls'.tr(),
                        items: provider.featuredHalls,
                        onSeeAll: widget.onSeeAllHalls,
                        onListingTap: _handleListingTap,
                        isFavourite: widget.isFavourite,
                        onFavouriteToggle: widget.onFavouriteToggle,
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),
                      HomeFeaturedSection(
                        title: 'home.featuredSupplies'.tr(),
                        items: provider.featuredSupplies,
                        onSeeAll: widget.onSeeAllSupplies,
                        onListingTap: _handleListingTap,
                        isFavourite: widget.isFavourite,
                        onFavouriteToggle: widget.onFavouriteToggle,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                  ],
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
