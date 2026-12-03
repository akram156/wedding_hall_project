import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_screen_header.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/pages/hall_details_page.dart';
import 'package:wedding_hall_project/features/listings/pages/supply_details_page.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider_resolver.dart';
import 'package:wedding_hall_project/features/listings/widgets/empty_listings_state.dart';
import 'package:wedding_hall_project/features/listings/widgets/listing_filter_bottom_sheet.dart';
import 'package:wedding_hall_project/features/listings/widgets/listing_search_bar.dart';
import 'package:wedding_hall_project/widgets/listing_card.dart';

/// Shared catalog view backing both [HallsListingPage] and [SuppliesListingPage].
class ListingsCatalogView extends StatefulWidget {
  const ListingsCatalogView({
    super.key,
    required this.type,
    this.listingsProvider,
    this.onListingTap,
    this.onBack,
    this.showBackButton = true,
    this.isFavourite,
    this.onFavouriteToggle,
  });

  final ListingType type;
  final ListingsProvider? listingsProvider;
  final ValueChanged<ListingModel>? onListingTap;
  final VoidCallback? onBack;
  final bool showBackButton;
  final bool Function(ListingModel item)? isFavourite;
  final ValueChanged<ListingModel>? onFavouriteToggle;

  @override
  State<ListingsCatalogView> createState() => _ListingsCatalogViewState();
}

class _ListingsCatalogViewState extends State<ListingsCatalogView> {
  late final TextEditingController _searchController;
  ListingsProvider? _ownedProvider;
  ListingsProvider? _activeProvider;
  Timer? _debounce;

  bool get _isHall => widget.type == ListingType.hall;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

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
        _syncQueryFromProvider();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_isHall &&
              _activeProvider!.halls.isEmpty &&
              !_activeProvider!.isLoadingHalls) {
            _activeProvider!.loadHalls();
          } else if (!_isHall &&
              _activeProvider!.supplies.isEmpty &&
              !_activeProvider!.isLoadingSupplies) {
            _activeProvider!.loadSupplies();
          }
        });
      }
    } else {
      _ownedProvider ??= ListingsProvider();
      if (_activeProvider != _ownedProvider) {
        _activeProvider?.removeListener(_onChanged);
        _activeProvider = _ownedProvider;
        _activeProvider!.addListener(_onChanged);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_isHall) {
            _activeProvider!.loadHalls();
          } else {
            _activeProvider!.loadSupplies();
          }
        });
      }
    }
  }

  void _syncQueryFromProvider() {
    final query = _isHall
        ? _activeProvider!.hallsQuery
        : _activeProvider!.suppliesQuery;
    if (_searchController.text != query) {
      _searchController.text = query;
    }
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _activeProvider?.removeListener(_onChanged);
    _ownedProvider?.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppDurations.fast, () {
      if (!mounted) return;
      if (_isHall) {
        _activeProvider?.loadHalls(query: value);
      } else {
        _activeProvider?.loadSupplies(query: value);
      }
    });
  }

  Future<void> _openFilterSheet() async {
    final currentFilter = _isHall
        ? _activeProvider!.hallsFilter
        : _activeProvider!.suppliesFilter;
    final result = await ListingFilterBottomSheet.show(
      context,
      type: widget.type,
      initialFilter: currentFilter,
    );
    if (result != null && mounted) {
      if (_isHall) {
        await _activeProvider?.loadHalls(filter: result);
      } else {
        await _activeProvider?.loadSupplies(filter: result);
      }
    }
  }

  void _clearAll() {
    _searchController.clear();
    if (_isHall) {
      _activeProvider?.resetHallsFilters();
    } else {
      _activeProvider?.resetSuppliesFilters();
    }
  }

  void _handleListingTap(ListingModel item) {
    if (widget.onListingTap != null) {
      widget.onListingTap!(item);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _isHall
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
    final provider = _activeProvider!;
    final items = _isHall ? provider.halls : provider.supplies;
    final isLoading = _isHall
        ? provider.isLoadingHalls
        : provider.isLoadingSupplies;
    final filter = _isHall ? provider.hallsFilter : provider.suppliesFilter;
    final query = _isHall ? provider.hallsQuery : provider.suppliesQuery;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          AfrahScreenHeader(
            title: _isHall
                ? 'listings.hallsTitle'.tr()
                : 'listings.suppliesTitle'.tr(),
            onBack: widget.onBack,
            showBackButton: widget.showBackButton,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenH,
                      AppSpacing.md,
                      AppSpacing.screenH,
                      AppSpacing.sm,
                    ),
                    child: ListingSearchBar(
                      controller: _searchController,
                      hintText: _isHall
                          ? 'listings.searchHallHint'.tr()
                          : 'listings.searchSupplyHint'.tr(),
                      activeFilterCount: filter.activeFilterCount,
                      onChanged: _onSearchChanged,
                      onClear: () {
                        _searchController.clear();
                        if (_isHall) {
                          provider.loadHalls(query: '');
                        } else {
                          provider.loadSupplies(query: '');
                        }
                      },
                      onFilterTap: _openFilterSheet,
                    ),
                  ),
                  Expanded(
                    child: isLoading && items.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : items.isEmpty
                        ? EmptyListingsState(
                            title: _isHall
                                ? 'listings.noHallsTitle'.tr()
                                : 'listings.noSuppliesTitle'.tr(),
                            subtitle: _isHall
                                ? 'listings.noHallsSubtitle'.tr()
                                : 'listings.noSuppliesSubtitle'.tr(),
                            showClearButton:
                                filter.hasActiveFilters || query.isNotEmpty,
                            onClearFilters: _clearAll,
                          )
                        : RefreshIndicator(
                            onRefresh: () => _isHall
                                ? provider.loadHalls()
                                : provider.loadSupplies(),
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: AppSpacing.screenPadding,
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: AppSpacing.listItemGap),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return ListingCard(
                                  listing: item,
                                  isFavourite:
                                      widget.isFavourite?.call(item) ?? false,
                                  onFavouriteToggle:
                                      widget.onFavouriteToggle == null
                                      ? null
                                      : () => widget.onFavouriteToggle!(item),
                                  onTap: () => _handleListingTap(item),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
