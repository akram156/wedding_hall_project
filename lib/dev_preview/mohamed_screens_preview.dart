import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/core/theme/theme_provider.dart';
import 'package:wedding_hall_project/features/home/pages/home_page.dart';
import 'package:wedding_hall_project/features/listings/models/listing_filter.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/pages/hall_details_page.dart';
import 'package:wedding_hall_project/features/listings/pages/halls_listing_page.dart';
import 'package:wedding_hall_project/features/listings/pages/supplies_listing_page.dart';
import 'package:wedding_hall_project/features/listings/pages/supply_details_page.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/listings/repositories/mock_listings_repository.dart';
import 'package:wedding_hall_project/features/listings/widgets/listing_filter_bottom_sheet.dart';
import 'package:wedding_hall_project/features/onboarding/pages/language_selection_page.dart';
import 'package:wedding_hall_project/features/onboarding/pages/role_selection_page.dart';
import 'package:wedding_hall_project/features/onboarding/pages/splash_page.dart';

/// Dev-only preview entrypoint for Mohamed's 8 screens and states.
///
/// Run directly without editing `main.dart`:
/// `flutter run -t lib/dev_preview/mohamed_screens_preview.dart`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => ListingsProvider()),
        ],
        child: const MohamedScreensPreviewApp(),
      ),
    ),
  );
}

class MohamedScreensPreviewApp extends StatelessWidget {
  const MohamedScreensPreviewApp({super.key});

  TextTheme _getTextTheme(BuildContext context) {
    final baseTextTheme = Theme.of(context).textTheme;
    return context.locale.languageCode == 'ar'
        ? GoogleFonts.tajawalTextTheme(baseTextTheme)
        : GoogleFonts.interTextTheme(baseTextTheme);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final textTheme = _getTextTheme(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mohamed Screens Preview',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.lightTheme.copyWith(textTheme: textTheme),
      darkTheme: AppTheme.darkTheme.copyWith(textTheme: textTheme),
      themeMode: themeProvider.themeMode,
      home: const MohamedScreensPreviewHome(),
    );
  }
}

class MohamedScreensPreviewHome extends StatefulWidget {
  const MohamedScreensPreviewHome({super.key});

  @override
  State<MohamedScreensPreviewHome> createState() =>
      _MohamedScreensPreviewHomeState();
}

class _MohamedScreensPreviewHomeState extends State<MohamedScreensPreviewHome> {
  final Set<String> _favouriteIds = {'hall-royal-palace'};

  bool _isFav(ListingModel item) => _favouriteIds.contains(item.id);

  void _toggleFav(ListingModel item) {
    setState(() {
      if (!_favouriteIds.remove(item.id)) {
        _favouriteIds.add(item.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isArabic = context.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mohamed Screens Preview'),
        actions: [
          TextButton(
            onPressed: () {
              context.setLocale(
                isArabic ? const Locale('en') : const Locale('ar'),
              );
            },
            child: Text(isArabic ? 'EN' : 'AR'),
          ),
          IconButton(
            onPressed: () => themeProvider.toggleTheme(),
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          ListTile(
            title: const Text('1. Splash / Welcome'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (routeContext) => SplashPage(
                  onComplete: () => Navigator.of(routeContext).pop(),
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('2. Language Selection'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (routeContext) => LanguageSelectionPage(
                  onLanguageSelected: (_) => Navigator.of(routeContext).pop(),
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('3. Role Selection'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (routeContext) => RoleSelectionPage(
                  onSelectProvider: () => Navigator.of(routeContext).pop(),
                  onSelectClient: () => Navigator.of(routeContext).pop(),
                  onSignInTap: () => Navigator.of(routeContext).pop(),
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('4. Home Page'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HomePage(
                  isFavourite: _isFav,
                  onFavouriteToggle: _toggleFav,
                  onSeeAllHalls: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HallsListingPage(
                        isFavourite: _isFav,
                        onFavouriteToggle: _toggleFav,
                      ),
                    ),
                  ),
                  onSeeAllSupplies: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SuppliesListingPage(
                        isFavourite: _isFav,
                        onFavouriteToggle: _toggleFav,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('5a. Wedding Halls — Populated'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HallsListingPage(
                  isFavourite: _isFav,
                  onFavouriteToggle: _toggleFav,
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('5b. Wedding Halls — Empty State'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HallsListingPage(
                  listingsProvider: ListingsProvider(
                    repository: MockListingsRepository(seedListings: const []),
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('5c. Filter Bottom Sheet (Halls)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => ListingFilterBottomSheet.show(
              context,
              type: ListingType.hall,
              initialFilter: const ListingFilter(),
            ),
          ),
          ListTile(
            title: const Text('6a. Wedding Supplies — Populated'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SuppliesListingPage(
                  isFavourite: _isFav,
                  onFavouriteToggle: _toggleFav,
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('6b. Wedding Supplies — Empty State'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SuppliesListingPage(
                  listingsProvider: ListingsProvider(
                    repository: MockListingsRepository(seedListings: const []),
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('7. Hall Details'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final hall = await MockListingsRepository(
                latency: Duration.zero,
              ).getListingById('hall-palace-fetes');
              if (!context.mounted || hall == null) return;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HallDetailsPage(
                    listing: hall,
                    isFavourite: _isFav(hall),
                    onFavouriteToggle: () => _toggleFav(hall),
                  ),
                ),
              );
            },
          ),
          ListTile(
            title: const Text('8. Supply Details'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final supply = await MockListingsRepository(
                latency: Duration.zero,
              ).getListingById('supply-bmw-burgundy');
              if (!context.mounted || supply == null) return;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SupplyDetailsPage(
                    listing: supply,
                    isFavourite: _isFav(supply),
                    onFavouriteToggle: () => _toggleFav(supply),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
