import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_screen_header.dart';
import 'package:wedding_hall_project/features/favourites/providers/favourites_provider.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/widgets/listing_card.dart';

/// My Favourites screen supporting both empty and populated states, segmented
/// filtering (All / Halls / Supplies), and animated item removal.
///
/// Matches the "favourites" (`367:5019`) and "favourites-empty" (`367:5113`)
/// Figma frames. Does NOT include `CircleNavBar` (owned by `ContainerPage`).
class FavouritePage extends StatefulWidget {
  const FavouritePage({
    super.key,
    this.favouritesProvider,
    this.onListingTap,
    this.onBack,
  });

  final FavouritesProvider? favouritesProvider;
  final ValueChanged<ListingModel>? onListingTap;
  final VoidCallback? onBack;

  @override
  State<FavouritePage> createState() => _FavouritePageState();
}

class _FavouritePageState extends State<FavouritePage> {
  FavouritesProvider? _resolvedProvider;
  FavouritesProvider? _ownedProvider;

  FavouritesProvider get _provider => _resolvedProvider!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.favouritesProvider != null) {
      _resolvedProvider = widget.favouritesProvider;
      return;
    }
    try {
      _resolvedProvider = Provider.of<FavouritesProvider>(
        context,
        listen: false,
      );
    } on ProviderNotFoundException {
      _ownedProvider ??= FavouritesProvider();
      _resolvedProvider = _ownedProvider;
    }
  }

  @override
  void dispose() {
    _ownedProvider?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          AfrahScreenHeader(
            title: 'favourites.title'.tr(),
            onBack: widget.onBack,
            showBackButton:
                widget.onBack != null || Navigator.of(context).canPop(),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: ListenableBuilder(
                listenable: _provider,
                builder: (context, _) {
                  final items = _provider.filteredItems;

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.xl,
                          AppSpacing.lg,
                          AppSpacing.xl,
                          AppSpacing.lg,
                        ),
                        child: _FavouritesSegmentedBar(
                          selectedTab: _provider.selectedTab,
                          allCount: _provider.allCount,
                          onSelectTab: _provider.selectTab,
                        ),
                      ),
                      Expanded(
                        child: _provider.isLoading
                            ? Center(
                                child: CircularProgressIndicator(
                                  color: colorScheme.primary,
                                ),
                              )
                            : AnimatedSwitcher(
                                duration: AppDurations.normal,
                                child: items.isEmpty
                                    ? const _FavouritesEmptyState()
                                    : RefreshIndicator(
                                        onRefresh: () =>
                                            _provider.loadFavourites(),
                                        child: ListView.separated(
                                          key: ValueKey(_provider.selectedTab),
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          padding:
                                              const EdgeInsetsDirectional.fromSTEB(
                                                AppSpacing.xl,
                                                0,
                                                AppSpacing.xl,
                                                AppSpacing.xl,
                                              ),
                                          itemCount: items.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(
                                                height: AppSpacing.lg,
                                              ),
                                          itemBuilder: (context, index) {
                                            final item = items[index];
                                            return ListingCard(
                                              key: ValueKey(item.id),
                                              listing: item,
                                              isFavourite: true,
                                              onFavouriteToggle: () => _provider
                                                  .removeFavourite(item),
                                              onTap: widget.onListingTap != null
                                                  ? () => widget.onListingTap!(
                                                      item,
                                                    )
                                                  : null,
                                            );
                                          },
                                        ),
                                      ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavouritesSegmentedBar extends StatelessWidget {
  const _FavouritesSegmentedBar({
    required this.selectedTab,
    required this.allCount,
    required this.onSelectTab,
  });

  final FavouriteFilterTab selectedTab;
  final int allCount;
  final ValueChanged<FavouriteFilterTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activePillColor = Color.alphaBlend(
      colorScheme.secondary.withValues(alpha: 0.28),
      colorScheme.surface,
    );

    return Container(
      height: AppSizes.tabBarHeight,
      padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.chip,
      ),
      child: Row(
        children: [
          _SegmentTabButton(
            label: 'favourites.tabAll'.tr(namedArgs: {'count': '$allCount'}),
            isSelected: selectedTab == FavouriteFilterTab.all,
            activeColor: activePillColor,
            onTap: () => onSelectTab(FavouriteFilterTab.all),
          ),
          const SizedBox(width: AppSpacing.xs),
          _SegmentTabButton(
            label: 'favourites.tabHalls'.tr(),
            isSelected: selectedTab == FavouriteFilterTab.halls,
            activeColor: activePillColor,
            onTap: () => onSelectTab(FavouriteFilterTab.halls),
          ),
          const SizedBox(width: AppSpacing.xs),
          _SegmentTabButton(
            label: 'favourites.tabSupplies'.tr(),
            isSelected: selectedTab == FavouriteFilterTab.supplies,
            activeColor: activePillColor,
            onTap: () => onSelectTab(FavouriteFilterTab.supplies),
          ),
        ],
      ),
    );
  }
}

class _SegmentTabButton extends StatelessWidget {
  const _SegmentTabButton({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Expanded(
      child: Material(
        color: isSelected ? activeColor : Colors.transparent,
        borderRadius: AppRadius.chip,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.chip,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium
                  ?.merge(AppTextStyles.body)
                  .copyWith(
                    color: colorScheme.primary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FavouritesEmptyState extends StatelessWidget {
  const _FavouritesEmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.7);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/empty_favourites.png',
              width: AppSizes.emptyStateIllustration,
              height: AppSizes.emptyStateIllustration,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'favourites.emptyTitle'.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.merge(AppTextStyles.detailsTitle)
                  .copyWith(color: colorScheme.primary),
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.emptyStateIllustration * 2,
              ),
              child: Text(
                'favourites.emptySubtitle'.tr(),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.merge(AppTextStyles.body)
                    .copyWith(color: mutedColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
