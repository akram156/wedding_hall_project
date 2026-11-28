import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/core/theme/theme_provider.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_in_page.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_up_page.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/auth/repositories/mock_auth_repository.dart';
import 'package:wedding_hall_project/features/favourites/pages/favourite_page.dart';
import 'package:wedding_hall_project/features/favourites/providers/favourites_provider.dart';
import 'package:wedding_hall_project/features/favourites/repositories/mock_favourites_repository.dart';
import 'package:wedding_hall_project/features/profile/pages/edit_profile_modal.dart';
import 'package:wedding_hall_project/features/profile/pages/profile_page.dart';

/// Dev-only preview entrypoint for Afrah's 5 screens and states.
///
/// Run directly without editing `main.dart`:
/// `flutter run -t lib/dev_preview/afrah_screens_preview.dart`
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
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => FavouritesProvider()),
        ],
        child: const AfrahScreensPreviewApp(),
      ),
    ),
  );
}

/// Root MaterialApp mirroring `main.dart` theme and localization setup for previewing.
class AfrahScreensPreviewApp extends StatelessWidget {
  const AfrahScreensPreviewApp({super.key});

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
      title: 'Afrah Dev Preview',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.lightTheme.copyWith(textTheme: textTheme),
      darkTheme: AppTheme.darkTheme.copyWith(textTheme: textTheme),
      themeMode: themeProvider.themeMode,
      home: const AfrahScreensPreviewHome(),
    );
  }
}

/// Interactive launcher for testing all 5 screens, LTR/RTL, and Light/Dark modes.
class AfrahScreensPreviewHome extends StatelessWidget {
  const AfrahScreensPreviewHome({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final isArabic = context.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Afrah Dev Preview'),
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
            title: const Text('1. Sign In'),
            subtitle: const Text(
              'Success: any valid email | Error: fail@afrah.dz',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (routeContext) => SignInPage(
                  onSignedIn: () => Navigator.of(routeContext).pop(),
                  onSignUpTap: () => Navigator.of(routeContext).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => const SignUpPage()),
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            title: const Text('2. Sign Up (Create Account)'),
            subtitle: const Text('Error email: taken@afrah.dz'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const SignUpPage())),
          ),
          ListTile(
            title: const Text('3a. Profile — Guest State'),
            subtitle: Text(
              'Current auth: ${auth.isLoggedIn ? "Logged in" : "Guest"}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await auth.signOut();
              if (!context.mounted) return;
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
              );
            },
          ),
          ListTile(
            title: const Text('3b. Profile — Logged-in Provider State'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              auth.authRepository.syncUser(MockAuthRepository.demoProvider);
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
              );
            },
          ),
          ListTile(
            title: const Text('4. Edit Profile Modal'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              if (!auth.isLoggedIn) {
                auth.authRepository.syncUser(MockAuthRepository.demoProvider);
              }
              EditProfileModal.show(context);
            },
          ),
          ListTile(
            title: const Text('5a. My Favourites — Non-Empty'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FavouritePage(
                    favouritesProvider: FavouritesProvider(
                      repository: MockFavouritesRepository(),
                    ),
                  ),
                ),
              );
            },
          ),
          ListTile(
            title: const Text('5b. My Favourites — Empty State'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FavouritePage(
                    favouritesProvider: FavouritesProvider(
                      repository: MockFavouritesRepository(
                        initialItems: const [],
                      ),
                    ),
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
