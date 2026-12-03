import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wedding_hall_project/core/navigation/app_routes.dart';
import 'package:wedding_hall_project/pages/ContainerPage.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/core/theme/theme_provider.dart';
import 'package:wedding_hall_project/pages/listing.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_in_page.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_up_page.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/favourites/providers/favourites_provider.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/pages/hall_details_page.dart';
import 'package:wedding_hall_project/features/listings/pages/supply_details_page.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/onboarding/pages/language_selection_page.dart';
import 'package:wedding_hall_project/features/onboarding/pages/role_selection_page.dart';
import 'package:wedding_hall_project/features/onboarding/pages/splash_page.dart';

const String _hasCompletedOnboardingKey = 'has_completed_onboarding';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final hasCompletedOnboarding =
      prefs.getBool(_hasCompletedOnboardingKey) ?? false;

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => ListingsProvider()),
          ChangeNotifierProvider(create: (_) => FavouritesProvider()),
        ],
        child: MyApp(initialOnboardingCompleted: hasCompletedOnboarding),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.initialOnboardingCompleted = false});

  final bool initialOnboardingCompleted;

  TextTheme _getTextTheme(
    BuildContext context, {
    required ThemeData baseTheme,
  }) {
    final baseTextTheme = baseTheme.textTheme;
    final themed = context.locale.languageCode == 'ar'
        ? GoogleFonts.tajawalTextTheme(baseTextTheme)
        : GoogleFonts.interTextTheme(baseTextTheme);
    final onSurface = baseTheme.colorScheme.onSurface;
    return themed.apply(bodyColor: onSurface, displayColor: onSurface);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final lightTextTheme = _getTextTheme(
      context,
      baseTheme: AppTheme.lightTheme,
    );
    final darkTextTheme = _getTextTheme(
      context,
      baseTheme: AppTheme.darkTheme,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wedding Hall',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.lightTheme.copyWith(textTheme: lightTextTheme),
      darkTheme: AppTheme.darkTheme.copyWith(textTheme: darkTextTheme),
      themeMode: themeProvider.themeMode,
      routes: {AppRoutes.myListings: (_) => const Listing()},
      onGenerateRoute: (settings) {
        if (settings.name != AppRoutes.listingDetails) return null;
        final listing = settings.arguments;
        if (listing is! ListingModel) return null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) {
            final favourites = context.read<FavouritesProvider>();
            void onToggle() {
              favourites.toggleFavourite(listing);
            }
            return ListenableBuilder(
              listenable: favourites,
              builder: (context, _) {
                final isFavourite = favourites.items.any(
                  (item) => item.id == listing.id,
                );
                return listing.type == ListingType.hall
                    ? HallDetailsPage(
                        listing: listing,
                        isFavourite: isFavourite,
                        onFavouriteToggle: onToggle,
                      )
                    : SupplyDetailsPage(
                        listing: listing,
                        isFavourite: isFavourite,
                        onFavouriteToggle: onToggle,
                      );
              },
            );
          },
        );
      },
      home: AppLaunchFlow(
        initialOnboardingCompleted: initialOnboardingCompleted,
      ),
    );
  }
}

class AppLaunchFlow extends StatelessWidget {
  const AppLaunchFlow({super.key, this.initialOnboardingCompleted = false});

  final bool initialOnboardingCompleted;

  Future<void> _markOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasCompletedOnboardingKey, true);
  }

  Future<void> _openContainer(BuildContext context) async {
    await _markOnboardingCompleted();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const ContainerPage()),
      (_) => false,
    );
  }

  void _openAuth(
    BuildContext context, {
    required bool signUp,
    bool replace = false,
  }) {
    final auth = context.read<AuthProvider>();
    final route = MaterialPageRoute<void>(
      builder: (authContext) => signUp
          ? SignUpPage(
              authProvider: auth,
              onBack: () => Navigator.of(authContext).maybePop(),
              onRegistered: () => _openContainer(authContext),
              onSignInTap: () =>
                  _openAuth(authContext, signUp: false, replace: true),
            )
          : SignInPage(
              authProvider: auth,
              onBack: () => Navigator.of(authContext).maybePop(),
              onSignedIn: () => _openContainer(authContext),
              onSignUpTap: () =>
                  _openAuth(authContext, signUp: true, replace: true),
            ),
    );
    if (replace) {
      Navigator.of(context).pushReplacement<void, void>(route);
    } else {
      Navigator.of(context).push<void>(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SplashPage(
      onComplete: () {
        if (initialOnboardingCompleted) {
          _openContainer(context);
          return;
        }
        Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute<void>(
            builder: (languageContext) => LanguageSelectionPage(
              onLanguageSelected: (_) {
                Navigator.of(languageContext).pushReplacement<void, void>(
                  MaterialPageRoute<void>(
                    builder: (roleContext) => RoleSelectionPage(
                      onSelectProvider: () =>
                          _openAuth(roleContext, signUp: true),
                      onSelectClient: () => _openContainer(roleContext),
                      onSignInTap: () => _openAuth(roleContext, signUp: false),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
