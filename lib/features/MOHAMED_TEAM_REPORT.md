# Team Report — Onboarding, Home, Catalog & Details (`feat/onboarding-home-catalog`)

Author: Mohamed (Team Leader)  
Scope: 8 screens (`SplashPage`, `LanguageSelectionPage`, `RoleSelectionPage`, `HomePage`, `HallsListingPage`, `SuppliesListingPage`, `HallDetailsPage`, `SupplyDetailsPage`), shared `ListingCard` + `ListingModel` + `ListingFilter`, `ListingsRepository` / `MockListingsRepository` / `ListingsProvider`, Algerian Wilayas/Communes dataset, Filter bottom sheet, Availability calendar, localized EN/AR copy, dev preview harness, and widget tests. No Firebase SDK or `url_launcher` is added yet.

---

## 1. Summary

| Screen / Module | File | Status | Notes |
| --- | --- | --- | --- |
| Splash / Welcome | `lib/features/onboarding/pages/splash_page.dart` | Complete | Floral ivory/dark background, logo, tagline, divider, auto-timer + tap to continue |
| Language Selection | `lib/features/onboarding/pages/language_selection_page.dart` | Complete | Dark venue backdrop, `العربية` / `French` (coming soon snackbar) / `English` |
| Role Selection | `lib/features/onboarding/pages/role_selection_page.dart` | Complete | Provider & Client role cards + bottom Sign In link |
| Home | `lib/features/home/pages/home_page.dart` | Complete (Mocked Catalog) | Wordmark, hero banner, My listings shortcut, Featured Halls & Supplies carousels |
| Wedding Halls Listing | `lib/features/listings/pages/halls_listing_page.dart` | Complete (Mocked Catalog) | Live search, active-filter badge, Filter sheet, `ListingCard` feed, empty state |
| Wedding Supplies Listing | `lib/features/listings/pages/supplies_listing_page.dart` | Complete (Mocked Catalog) | Live search, category filter, `ListingCard` feed, empty state |
| Hall Details | `lib/features/listings/pages/hall_details_page.dart` | Complete (Mocked Details) | Gallery, address, capacity, olive-green price, feature chips, map card, calendar, Phone/WhatsApp |
| Supply Details | `lib/features/listings/pages/supply_details_page.dart` | Complete (Mocked Details) | Shares `ListingDetailsScaffold`; adds `Delivery available` badge |
| Shared `ListingCard` | `lib/widgets/listing_card.dart` | Complete | Shared horizontal card for Home, Halls, Supplies, Favourites, and My Listings |

---

## 2. Files Created / Files Changed

### Created Files
- **Shared Widget:**
  - `lib/widgets/listing_card.dart`
- **Onboarding (`lib/features/onboarding/`):**
  - `widgets/onboarding_backdrop.dart`
  - `widgets/language_option_button.dart`
  - `widgets/role_option_card.dart`
  - `pages/splash_page.dart`
  - `pages/language_selection_page.dart`
  - `pages/role_selection_page.dart`
- **Home (`lib/features/home/`):**
  - `widgets/home_hero_banner.dart`
  - `widgets/home_my_listings_card.dart`
  - `widgets/home_featured_section.dart`
  - `pages/home_page.dart`
- **Listings & Details (`lib/features/listings/`):**
  - `models/algeria_locations.dart`
  - `models/listing_model.dart`
  - `models/listing_filter.dart`
  - `repositories/listings_repository.dart`
  - `repositories/mock_listings_repository.dart`
  - `providers/listings_provider.dart`
  - `providers/listings_provider_resolver.dart`
  - `widgets/listing_search_bar.dart`
  - `widgets/listing_filter_bottom_sheet.dart`
  - `widgets/empty_listings_state.dart`
  - `widgets/listing_image_gallery.dart`
  - `widgets/listing_location_card.dart`
  - `widgets/availability_calendar_widget.dart`
  - `widgets/listing_contact_bar.dart`
  - `widgets/listing_details_scaffold.dart`
  - `pages/halls_listing_page.dart`
  - `pages/supplies_listing_page.dart`
  - `pages/hall_details_page.dart`
  - `pages/supply_details_page.dart`
- **Dev Preview, Tests & Report:**
  - `lib/dev_preview/mohamed_screens_preview.dart` *(dev-only harness)*
  - `test/features/onboarding_home_catalog_test.dart`
  - `lib/features/MOHAMED_TEAM_REPORT.md`

### Modified Shared Files (Additive Only)
- `assets/translations/en.json` & `assets/translations/ar.json`: added contiguous blocks under `onboarding.*`, `home.*`, `listings.*`, `filter.*`, and `details.*` without altering existing `nav.*`, `common.*`, `auth.*`, `profile.*`, or `favourites.*` keys.

---

## 3. Public API

### Pages & Modals
- `SplashPage({Key? key, VoidCallback? onComplete, Duration delay = const Duration(seconds: 2)})`
- `LanguageSelectionPage({Key? key, ValueChanged<Locale>? onLanguageSelected})`
- `RoleSelectionPage({Key? key, VoidCallback? onSelectProvider, VoidCallback? onSelectClient, VoidCallback? onSignInTap})`
- `HomePage({Key? key, ListingsProvider? listingsProvider, bool showMyListingsCard = true, VoidCallback? onOpenMyListings, VoidCallback? onSeeAllHalls, VoidCallback? onSeeAllSupplies, ValueChanged<ListingModel>? onListingTap, bool Function(ListingModel)? isFavourite, ValueChanged<ListingModel>? onFavouriteToggle})`
- `HallsListingPage({Key? key, ListingsProvider? listingsProvider, ValueChanged<ListingModel>? onListingTap, VoidCallback? onBack, bool showBackButton = true, bool Function(ListingModel)? isFavourite, ValueChanged<ListingModel>? onFavouriteToggle})`
- `SuppliesListingPage({Key? key, ListingsProvider? listingsProvider, ValueChanged<ListingModel>? onListingTap, VoidCallback? onBack, bool showBackButton = true, bool Function(ListingModel)? isFavourite, ValueChanged<ListingModel>? onFavouriteToggle})`
- `HallDetailsPage` / `SupplyDetailsPage` (`{Key? key, required ListingModel listing, bool isFavourite = false, VoidCallback? onFavouriteToggle, VoidCallback? onBack, VoidCallback? onOpenMap, VoidCallback? onCallTap, VoidCallback? onWhatsAppTap}`)
- `ListingFilterBottomSheet.show(BuildContext context, {required ListingType type, required ListingFilter initialFilter}) -> Future<ListingFilter?>`

### Models, Repository & Provider
- `ListingModel` (`ListingType.hall` | `ListingType.supply`, `SupplyCategory`: `decoration`, `dresses`, `cars`, `lighting`, `catering`).
- `ListingFilter`: `{String? wilayaEn, String? communeEn, int? minCapacity, SupplyCategory? category, DateTime? availabilityDate, double minPrice = 0, double maxPrice = 500000}`.
- `ListingsRepository`: `getFeaturedHalls()`, `getFeaturedSupplies()`, `getHalls({query, filter})`, `getSupplies({query, filter})`, `getListingById(id)`.
- `ListingsProvider extends ChangeNotifier`: `loadFeatured()`, `loadHalls({query, filter})`, `loadSupplies({query, filter})`, `resetHallsFilters()`, `resetSuppliesFilters()`.

---

## 4. Integration Instructions per Teammate

### Leader (`main.dart` & `ContainerPage.dart`)
1. Register `ListingsProvider` in `MultiProvider` inside `lib/main.dart` alongside `ThemeProvider`, `AuthProvider`, and `FavouritesProvider`.
2. Wire app entry (`SplashPage` -> `LanguageSelectionPage` -> `RoleSelectionPage` -> `ContainerPage` for Client, or Afrah's `SignUpPage`/`SignInPage` for Provider).
3. In `ContainerPage.dart`, replace placeholder tabs:
   - Tab `0`: `HallsListingPage(showBackButton: false, ...)`
   - Tab `1`: `SuppliesListingPage(showBackButton: false, ...)`
   - Tab `2`: `HomePage(showMyListingsCard: auth.isProvider, onSeeAllHalls: () => _jumpToTab(0), onSeeAllSupplies: () => _jumpToTab(1), ...)`
   - Tab `3`: Afrah's `FavouritePage`
   - Tab `4`: Afrah's `ProfilePage`

### Afrah (`FavouritePage` Swap)
1. Replace `TempListingItem` with `ListingModel` (`lib/features/listings/models/listing_model.dart`) in `FavouritesRepository` and `FavouritesProvider`.
2. Replace `TempListingCard(...)` with `ListingCard(listing: item, isFavourite: true, onFavouriteToggle: () => provider.removeFavourite(item), onTap: ...)` from `package:wedding_hall_project/widgets/listing_card.dart`.
3. Every `TempListingCard` field maps 1:1 to `ListingModel`: `primaryImage`, `localizedTitle(lang)`, `localizedWilaya(lang)`, `guestCapacity`, `supplyCategory?.translationKey.tr()`, `priceDz`.
4. Pass `isFavourite` and `onFavouriteToggle` from `FavouritesProvider` into `HomePage`, `HallsListingPage`, and `SuppliesListingPage` so hearts stay synced across all tabs.

### Akram (`MyListings`, `PublishHall`, `PublishSupply`)
1. Reuse `ListingCard` (`package:wedding_hall_project/widgets/listing_card.dart`) and `ListingModel`.
2. Reuse `AlgeriaLocations.wilayas` (`lib/features/listings/models/algeria_locations.dart`) for Wilaya/Commune dropdowns and `SupplyCategory.values` for Supply categories.

---

## 5. Reusable Pieces Others Can Use
- `ListingCard`: `package:wedding_hall_project/widgets/listing_card.dart`
- `ListingModel` & `SupplyCategory`: `package:wedding_hall_project/features/listings/models/listing_model.dart`
- `AlgeriaLocations`: `package:wedding_hall_project/features/listings/models/algeria_locations.dart`
- `ListingFilterBottomSheet`: `package:wedding_hall_project/features/listings/widgets/listing_filter_bottom_sheet.dart`
- `AvailabilityCalendarWidget`: `package:wedding_hall_project/features/listings/widgets/availability_calendar_widget.dart`
- `EmptyListingsState`: `package:wedding_hall_project/features/listings/widgets/empty_listings_state.dart`
- `ListingDetailsScaffold`: `package:wedding_hall_project/features/listings/widgets/listing_details_scaffold.dart`

---

## 6. Design Deviations & Missing Assets to Export
- **Missing Figma Exports (currently using clean in-repo fallbacks):**
  1. Dedicated Home Hero Banner image (`HomeHeroBanner` currently overlays a burgundy gradient on `sample_hall.png`).
  2. Dedicated BMW burgundy car image (`BMW burgundy` currently uses `sample_flowers.png` as fallback).
  3. Map preview screenshot (`ListingLocationCard` currently draws a clean vector map grid + address pin).
  4. Empty-search illustration PNG (`EmptyListingsState` currently renders a matching circular burgundy/ivory magnifying-glass + X vector badge).
- **External Links (`Maps`, `Phone`, `Whatsapp`):** `url_launcher` is not in `pubspec.yaml`, so tapping these buttons currently triggers optional callbacks or a localized `SnackBar` preview.
- **Constants File:** `AGENTS.md` references `app_sizes.dart`, while the repo uses `lib/core/constants/app_constants.dart`. All tokens were mapped to `app_constants.dart` without modifying it.

---

## 7. Future Firebase Integration (Not Implemented)
Implement `FirestoreListingsRepository implements ListingsRepository`:
- Collection: `/listings/{listingId}` with fields `{ type: "hall" | "supply", titleEn, titleAr, wilayaEn, wilayaAr, communeEn, communeAr, addressEn, addressAr, priceDz, guestCapacity, supplyCategory, deliveryAvailable, features, imageUrls, descriptionEn, descriptionAr, bookedDates, availableDates, phone, whatsapp, isFeatured, ownerId, createdAt }`.
- Register `ListingsProvider(repository: FirestoreListingsRepository())` in `main.dart`.

---

## 8. Test Notes
- **Preview Harness:** `flutter run -t lib/dev_preview/mohamed_screens_preview.dart`
- **Automated Tests:** `flutter test test/features/onboarding_home_catalog_test.dart`
  - Covers Splash/Language/Role callbacks, Home carousels, live search + Wilaya/capacity/price filtering, Empty states + Clear filters, Hall vs Supply Details rendering, and Arabic RTL layout on `320x568` without overflow.

---

## Prompt Snippet for Teammates' Agents

```text
Read lib/features/MOHAMED_TEAM_REPORT.md before integrating or referencing Onboarding, Home, Halls, Supplies, Details, or ListingCard.
- Shared card and models live at lib/widgets/listing_card.dart and lib/features/listings/models/listing_model.dart.
- Listings state lives in ListingsProvider (lib/features/listings/providers/listings_provider.dart). Register it in main.dart's MultiProvider and wire HomePage, HallsListingPage, and SuppliesListingPage into ContainerPage using the callbacks in MOHAMED_TEAM_REPORT.md.
```
