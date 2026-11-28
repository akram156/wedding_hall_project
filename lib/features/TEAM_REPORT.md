# Team Report — Auth, Profile & Favourites (`feat/auth-profile-favourites`)

Author: Afrah  
Scope: 5 screens (`SignInPage`, `SignUpPage`, `ProfilePage`, `EditProfileModal`, `FavouritePage`), MVP-only in-memory mock data, repository interfaces intended as future integration seams, localization keys, and exported Figma assets. No Firebase SDK, Firebase configuration, or Firebase implementation is included.

---

## 1. Summary

| Screen / Module | File | Status | Notes |
| --- | --- | --- | --- |
| Sign In | `lib/features/auth/pages/sign_in_page.dart` | Complete (Mocked Auth) | Matches Figma `SIgn in` (`367:4815`); supports validation, loading, error banner, optional Sign Up link |
| Sign Up | `lib/features/auth/pages/sign_up_page.dart` | Complete (Mocked Auth) | Matches Figma `Create Account` (`367:4424`); Algerian phone validation, password match, avatar badge notice |
| Profile | `lib/features/profile/pages/profile_page.dart` | Complete (Mocked Auth) | Supports Guest, Logged-in Provider, inline Language switcher (`العربية`, `Français` coming soon, `English`), static info dialogs, and Sign Out |
| Edit Profile | `lib/features/profile/pages/edit_profile_modal.dart` | Complete (Mocked Profile) | Keyboard-safe bottom sheet (`EditProfileModal.show(context)`) pre-filled from `AuthProvider` |
| My Favourites | `lib/features/favourites/pages/favourite_page.dart` | Complete (Mocked Favourites + TEMP Card) | Segmented `All (N)` / `Halls` / `Supplies` tabs, live counts, heart removal, and empty state |

---

## 2. Files Created / Files Changed

### Created Files
- **Auth (`lib/features/auth/`):**
  - `models/user_model.dart`
  - `repositories/auth_repository.dart`
  - `repositories/mock_auth_repository.dart`
  - `providers/auth_provider.dart`
  - `providers/auth_provider_resolver.dart`
  - `utils/auth_validators.dart`
  - `widgets/afrah_auth_prompt_link.dart`
  - `widgets/afrah_avatar.dart`
  - `widgets/afrah_floral_background.dart`
  - `widgets/afrah_primary_button.dart`
  - `widgets/afrah_screen_header.dart`
  - `widgets/afrah_text_field.dart`
  - `pages/sign_in_page.dart`
  - `pages/sign_up_page.dart`
- **Profile (`lib/features/profile/`):**
  - `repositories/profile_repository.dart`
  - `repositories/mock_profile_repository.dart`
  - `widgets/profile_menu_row.dart`
  - `pages/profile_page.dart`
  - `pages/edit_profile_modal.dart`
- **Favourites (`lib/features/favourites/`):**
  - `models/temp_listing_item.dart` (`// TEMP:` placeholder model)
  - `repositories/favourites_repository.dart`
  - `repositories/mock_favourites_repository.dart`
  - `providers/favourites_provider.dart`
  - `widgets/temp_listing_card.dart` (`// TEMP:` placeholder card)
  - `pages/favourite_page.dart`
- **Assets (`assets/images/`):**
  - `afrah_logo.png` / `afrah_wordmark.png` (light theme; Figma `367:5271` / `367:5268`)
  - `afrah_logo_dark.png` / `afrah_wordmark_dark.png` (dark theme variants)
  - `floral_bg_light.png` (Figma `190:1225`)
  - `floral_bg_dark.png` (Figma `367:5332`)
  - `empty_favourites.png` (Figma `367:5136`)
  - `flag_en.png` (`367:4744`), `flag_fr.png` (`367:4751`), `flag_ar.png` (`367:4758`)
  - `sample_hall.png`, `sample_flowers.png`, `sample_dress.png` (for TEMP favourites seed)
- **Dev Preview & Tests:**
  - `lib/dev_preview/afrah_screens_preview.dart` *(dev-only harness — safe to delete before final release)*
  - `test/features/auth_profile_favourites_test.dart`

### Modified Shared Files (Additive Only)
- `pubspec.yaml`: added `- assets/images/` under `flutter.assets` (needed because image assets were exported from Figma and only `assets/translations/` was declared).
- `lib/core/theme/app_theme.dart`: added the shared `oliveGreen` price accent used by the temporary favourites card.
- `assets/translations/en.json` & `assets/translations/ar.json`: added contiguous blocks under prefixes:
  - `common.*` (`save`, `cancel`, `close`, `ok`, `confirm`, `dzCurrency`, `comingSoon`, `backTooltip`)
  - `auth.*` (`auth.errors.*`, form hints, headings, actions)
  - `profile.*` (guest/provider rows, language options, dialogs, edit profile sheet)
  - `favourites.*` (tabs, empty state, guest count, remove tooltip)
  *(Existing `nav.*` keys were left untouched.)*

---

## 3. Public API

### Pages & Modals
- `SignInPage({Key? key, AuthProvider? authProvider, VoidCallback? onSignedIn, VoidCallback? onSignUpTap, VoidCallback? onBack})`
- `SignUpPage({Key? key, AuthProvider? authProvider, VoidCallback? onRegistered, VoidCallback? onSignInTap, VoidCallback? onBack})`
- `ProfilePage({Key? key, AuthProvider? authProvider, ProfileRepository? profileRepository, VoidCallback? onCreateAccountTap, VoidCallback? onOpenMyListings, VoidCallback? onGoToFavourites, VoidCallback? onBack})`
- `EditProfileModal.show(BuildContext context, {AuthProvider? authProvider, ProfileRepository? profileRepository})` -> `Future<bool?>`
- `FavouritePage({Key? key, FavouritesProvider? favouritesProvider, ValueChanged<TempListingItem>? onListingTap, VoidCallback? onBack})`

### Models & Providers
- `UserModel`: `{String id, String firstName, String lastName, String email, String phone, String? avatarUrl, bool isProvider}` + `String get fullName`, `copyWith`, `fromJson`, `toJson`.
- `AuthProvider extends ChangeNotifier`:
  - `UserModel? get currentUser`, `bool get isLoggedIn`, `bool get isProvider`, `bool get isLoading`, `String? get errorKey`
  - `Future<bool> signIn({required String email, required String password})`
  - `Future<bool> signUp({required String firstName, required String lastName, required String email, required String phone, required String password})`
  - `Future<bool> updateProfile({required String fullName, required String email, required String phone, String? avatarUrl})`
  - `Future<void> signOut()`
- `FavouritesProvider extends ChangeNotifier`:
  - `List<TempListingItem> get items`, `List<TempListingItem> get filteredItems`, `FavouriteFilterTab get selectedTab`, `int get allCount`, `int get hallsCount`, `int get suppliesCount`
  - `void selectTab(FavouriteFilterTab tab)`
  - `Future<void> loadFavourites()`, `Future<void> removeFavourite(TempListingItem item)`, `Future<bool> toggleFavourite(TempListingItem item)`

### Repository Interfaces
- `AuthRepository`:
  - `UserModel? get currentUser`
  - `Stream<UserModel?> get authStateChanges`
  - `Future<UserModel?> getCurrentUser()`
  - `Future<UserModel> signIn({required String email, required String password})`
  - `Future<UserModel> signUp({required String firstName, required String lastName, required String email, required String phone, required String password})`
  - `Future<void> signOut()`
  - `void syncUser(UserModel user)`
- `ProfileRepository`:
  - `Future<UserModel> updateProfile({required UserModel currentUser, required String fullName, required String email, required String phone, String? avatarUrl})`
- `FavouritesRepository`:
  - `Future<List<TempListingItem>> getFavourites()`
  - `Future<bool> toggleFavourite(TempListingItem item)`
  - `Future<void> removeFavourite(String listingId)`

---

## 4. Integration Instructions per Teammate

### Leader (`main.dart` & `ContainerPage.dart`)
1. **Integration still required:** currently `main.dart` only registers `ThemeProvider`, and `ContainerPage.dart` still uses the legacy Profile and Favourite pages. The new feature pages are not yet part of the app's main navigation shell.
2. When integrating these screens, register shared providers in `MultiProvider` inside `lib/main.dart`:
   - `ChangeNotifierProvider(create: (_) => ThemeProvider())`
   - `ChangeNotifierProvider(create: (_) => AuthProvider())`
   - `ChangeNotifierProvider(create: (_) => FavouritesProvider())`
3. In `lib/pages/ContainerPage.dart`:
   - Replace placeholder `FavouritePage` (`lib/pages/Favoutite.dart`) with `package:wedding_hall_project/features/favourites/pages/favourite_page.dart`.
   - Replace placeholder `ProfilePage` (`lib/pages/Profile.dart`) with `package:wedding_hall_project/features/profile/pages/profile_page.dart`, passing:
     - `onGoToFavourites: () => _jumpToTab(3)`
     - `onOpenMyListings: () => Navigator.push(...MyListingsPage())`
     - `onCreateAccountTap: () => Navigator.push(...SignUpPage(...))`
4. `SignInPage` and `SignUpPage` are **pushed routes** (not bottom-nav tabs). `ProfilePage` and `FavouritePage` are **tabs** inside `ContainerPage` (neither contains `CircleNavBar`).
5. Note: `AGENTS.md` mentions `lib/core/constants/app_sizes.dart`, whereas the repo actually has `lib/core/constants/app_constants.dart`. Consider updating the filename reference in `AGENTS.md`.
6. Note: `main.dart` only registers `Locale('en')` and `Locale('ar')`. Once French (`fr.json`) is ready, add `Locale('fr')` to `supportedLocales` in `main.dart`.

### Mohamed (`Onboarding`, `Home`, `Halls`, `Supplies`, `Details`, `ListingCard`)
- **Role Selection:**
  - *Provider ("list your services")* -> push `SignUpPage(onRegistered: () => Navigator.pushReplacement(..., ContainerPage()))`
  - *"Already have an account? Sign In"* -> push `SignInPage(onSignedIn: () => Navigator.pushReplacement(..., ContainerPage()))`
- **Swapping `TempListingCard` in `FavouritePage`:**
  - `TempListingCard` (`lib/features/favourites/widgets/temp_listing_card.dart`) expects:
    - thumbnail image, title, wilaya, guest count (if hall) or supply category (if supply), price in DZ, `onTap`, and `onRemoveFavourite` (heart icon toggle).
  - Once `lib/widgets/listing_card.dart` + `HallModel` / `SupplyModel` exist:
    1. Agree on the shared listing model or a small favourites display model/adapter with Mohamed.
    2. Update `FavouritesRepository`, `FavouritesProvider`, and `FavouritePage.onListingTap` to use or map that agreed model; they currently depend on `TempListingItem`.
    3. Adapt the shared model's image, title, location, category/capacity, and price fields to the card's API, then replace `TempListingCard(...)` with `ListingCard(...)`. This is not necessarily a one-import/one-widget swap.
- **Heart Toggle Wiring:** From Home/Halls/Supplies/Details, call `context.read<FavouritesProvider>().toggleFavourite(item)` so hearts stay synced with `FavouritePage`.
- **Reusable Translation Keys:** `common.save`, `common.cancel`, `common.close`, `common.ok`, `common.dzCurrency`, `favourites.guestsCount` (`"{count} guests"`).

### Akram (`MyListings`, `PublishHall`, `PublishSupply`, `ListingPublished`)
- **Entry from Profile:** Wire `ProfilePage(onOpenMyListings: ...)` to push `MyListingsPage`.
- **Auth Guard:** Read `final auth = context.watch<AuthProvider>();` — check `auth.isLoggedIn` and `auth.isProvider` before publishing, and use `auth.currentUser?.id` / `auth.currentUser?.phone` to pre-fill the provider's phone number in Publish Hall Step 2.
- **Reusing Tabs:** `FavouritePage` implements the same `All / Halls / Supplies` segmented pill bar pattern you can mirror for `MyListingsPage` (`Halls / Supplies`).

---

## 5. Reusable Pieces Others Can Use (Currently in Feature Folders)

Teammates can import these directly now, or move them into `lib/widgets/` during Day 5 merge:
- `AfrahScreenHeader` — `package:wedding_hall_project/features/auth/widgets/afrah_screen_header.dart`
- `AfrahFloralBackground` — `package:wedding_hall_project/features/auth/widgets/afrah_floral_background.dart`
- `AfrahTextField` — `package:wedding_hall_project/features/auth/widgets/afrah_text_field.dart`
- `AfrahPrimaryButton` — `package:wedding_hall_project/features/auth/widgets/afrah_primary_button.dart`
- `AfrahAvatar` — `package:wedding_hall_project/features/auth/widgets/afrah_avatar.dart`
- `AfrahAuthPromptLink` — `package:wedding_hall_project/features/auth/widgets/afrah_auth_prompt_link.dart`
- `AuthValidators` — `package:wedding_hall_project/features/auth/utils/auth_validators.dart`
- `ProfileMenuGroup` & `ProfileMenuRow` — `package:wedding_hall_project/features/profile/widgets/profile_menu_row.dart`

---

## 6. Things Teammates Can Adjust

1. Replace `TempListingItem` / `TempListingCard` with Mohamed's `ListingCard` and shared listing models.
2. Register `AuthProvider` and `FavouritesProvider` in `main.dart`'s `MultiProvider`.
3. Wire `ContainerPage` tabs and cross-screen callbacks (`onGoToFavourites`, `onOpenMyListings`, `onCreateAccountTap`, `onListingTap`).
4. Add `Locale('fr')` + `assets/translations/fr.json` when French copy is finalized and replace the `coming soon` SnackBar in `ProfilePage`.

---

---

## 7. Future Firebase Integration (Not Implemented)

The current repositories are in-memory MVP fakes. Their interfaces are intended to make a later Firebase integration more localized, but switching backends will still require Firebase adapters, data mapping, dependency registration, and error handling. The current screens do not connect to Firebase, and these interfaces do not imply that production persistence or authentication is already available.

1. **Auth:** Implement `FirebaseAuthRepository implements AuthRepository`:
   - `authStateChanges`: map `FirebaseAuth.instance.authStateChanges()` -> fetch `/users/{uid}` from Firestore into `UserModel`.
   - `signIn`: `signInWithEmailAndPassword` + load Firestore profile.
   - `signUp`: `createUserWithEmailAndPassword` + write `/users/{uid}` document.
   - `signOut`: `FirebaseAuth.instance.signOut()`.
2. **Profile:** Implement `FirestoreProfileRepository implements ProfileRepository`:
   - `updateProfile`: update `/users/{uid}` in Firestore (and optionally `FirebaseAuth.currentUser?.updateDisplayName`).
3. **Favourites:** Implement `FirestoreFavouritesRepository implements FavouritesRepository`:
   - Store favourite listing IDs under `/users/{uid}/favourites/{listingId}` (or an array of IDs on `/users/{uid}` resolved against `/listings`). The current repository returns full `TempListingItem` objects, so the Firebase implementation will also need to resolve IDs to shared listing data.
4. **Suggested Firestore Shapes:**
   - `users/{uid}`: `{ firstName, lastName, email, phone, avatarUrl, isProvider, createdAt }`
   - `users/{uid}/favourites/{listingId}`: `{ listingId, type: "hall" | "supply", savedAt }`
5. Register the Firebase-backed repositories in the app's composition root and share the resulting providers across the profile, sign-in/sign-up, and favourites routes. Do not rely on the current provider defaults, which intentionally instantiate mock repositories when none are injected.
6. Map Firebase/Firestore failures to the feature exceptions and localized error keys, and define recovery behavior for favourites requests that fail after an optimistic UI update.
7. Before wiring a Firebase `ProfileRepository`, pass it through the `AuthProvider` that handles `updateProfile`; the optional `ProfilePage`/`EditProfileModal` repository parameter is not currently used by that save path.

---

## 8. Test Notes

- **Preview Harness:** Run `flutter run -t lib/dev_preview/afrah_screens_preview.dart` (does not alter `main.dart`; delete `lib/dev_preview/` before final submission if desired).
- **Mock Credentials:**
  - Sign In success: any valid email + password >= 6 chars (e.g. `soumaya_benali@gmail.com` / `123456`).
  - Sign In error: `fail@afrah.dz` + any >= 6 char password.
  - Sign Up error: `taken@afrah.dz`.
  - Phone validation: Algerian mobile format `05xxxxxxxx`, `06xxxxxxxx`, or `07xxxxxxxx`.
- **Automated Tests:** `test/features/auth_profile_favourites_test.dart` covers Sign In validation + error/success, Sign Up Algerian phone + password matching, Profile guest/logged-in/language/edit-modal/sign-out flows, Favourites filtering + live counts + removal down to empty state, and Arabic RTL rendering on a `320x568` small phone without RenderFlex overflow.

---

## Prompt Snippet for Teammates' Agents

```text
Read lib/features/TEAM_REPORT.md before integrating or referencing Auth, Profile, Edit Profile, or My Favourites.
- Do NOT modify files inside lib/features/auth/, lib/features/profile/, or lib/features/favourites/ unless swapping TempListingCard in favourite_page.dart for Mohamed's shared ListingCard.
- Auth state lives in AuthProvider (lib/features/auth/providers/auth_provider.dart) and favourites state in FavouritesProvider (lib/features/favourites/providers/favourites_provider.dart). Register both in main.dart's MultiProvider and wire ProfilePage/FavouritePage into ContainerPage using the callbacks documented in TEAM_REPORT.md.
```
