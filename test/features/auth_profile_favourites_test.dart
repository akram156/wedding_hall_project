import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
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

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  static final Map<String, Map<String, dynamic>> _cache = {};

  static Future<void> preload() async {
    for (final code in ['en', 'ar']) {
      final jsonString = await rootBundle.loadString(
        'assets/translations/$code.json',
      );
      _cache[code] = json.decode(jsonString) as Map<String, dynamic>;
    }
  }

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    return _cache[locale.languageCode];
  }
}

Future<void> _pumpLocalizedApp(
  WidgetTester tester,
  Widget child, {
  Locale startLocale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: startLocale,
      saveLocale: false,
      assetLoader: const _TestAssetLoader(),
      child: Builder(
        builder: (context) {
          return ChangeNotifierProvider(
            create: (_) => ThemeProvider(),
            child: MaterialApp(
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              theme: AppTheme.lightTheme,
              home: child,
            ),
          );
        },
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    const prefsChannel = MethodChannel('plugins.flutter.io/shared_preferences');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(prefsChannel, (call) async {
          if (call.method == 'getAll') {
            return <String, Object>{};
          }
          return true;
        });
    await EasyLocalization.ensureInitialized();
    await _TestAssetLoader.preload();
  });

  group('SignInPage', () {
    testWidgets('validates fields and handles mock failure then success', (
      tester,
    ) async {
      final authProvider = AuthProvider(authRepository: MockAuthRepository());
      var signedInCalled = false;

      await _pumpLocalizedApp(
        tester,
        SignInPage(
          authProvider: authProvider,
          onSignedIn: () => signedInCalled = true,
        ),
      );

      // Empty submit triggers validation errors
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('This field is required'), findsNWidgets(2));
      expect(signedInCalled, isFalse);

      // Invalid credentials email triggers repository error
      final fields = find.byType(TextFormField);
      await tester.enterText(
        fields.at(0),
        MockAuthRepository.failingSignInEmail,
      );
      await tester.enterText(fields.at(1), 'secret123');
      await tester.tap(find.text('Sign In'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(
        find.text('Incorrect email or password. Please try again.'),
        findsOneWidget,
      );
      expect(signedInCalled, isFalse);

      // Valid credentials succeed
      await tester.enterText(fields.at(0), 'soumaya_benali@gmail.com');
      await tester.tap(find.text('Sign In'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(signedInCalled, isTrue);
      expect(authProvider.isLoggedIn, isTrue);

      authProvider.dispose();
    });
  });

  group('SignUpPage', () {
    testWidgets('validates Algerian phone and matching passwords', (
      tester,
    ) async {
      final authProvider = AuthProvider(authRepository: MockAuthRepository());
      var registered = false;

      await _pumpLocalizedApp(
        tester,
        SignUpPage(
          authProvider: authProvider,
          onRegistered: () => registered = true,
        ),
      );

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Amira');
      await tester.enterText(fields.at(1), 'Khelifi');
      await tester.enterText(fields.at(2), 'amira@afrah.dz');
      await tester.enterText(fields.at(3), '0123456789'); // invalid prefix
      await tester.enterText(fields.at(4), 'password123');
      await tester.enterText(fields.at(5), 'mismatch123');

      final registerButton = find.text('Register');
      await tester.ensureVisible(registerButton);
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid Algerian phone number (e.g. 0554616592)'),
        findsOneWidget,
      );
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(registered, isFalse);

      await tester.enterText(fields.at(3), '0554616592');
      await tester.enterText(fields.at(5), 'password123');
      await tester.ensureVisible(registerButton);
      await tester.tap(registerButton);
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();

      expect(registered, isTrue);
      expect(authProvider.currentUser?.fullName, 'Amira Khelifi');

      authProvider.dispose();
    });
  });

  group('ProfilePage & EditProfileModal', () {
    testWidgets(
      'renders guest state, logged-in state, edit modal, and sign out',
      (tester) async {
        final repo = MockAuthRepository();
        final authProvider = AuthProvider(authRepository: repo);

        await _pumpLocalizedApp(
          tester,
          ProfilePage(authProvider: authProvider),
        );

        // Guest state
        expect(find.text('Create Account'), findsOneWidget);
        expect(find.text('My Listings'), findsNothing);

        // Expand language dropdown
        await tester.tap(find.text('Language'));
        await tester.pumpAndSettle();
        expect(find.text('العربية'), findsOneWidget);
        expect(find.text('Français'), findsOneWidget);

        // Switch to logged-in provider
        repo.syncUser(MockAuthRepository.demoProvider);
        await tester.pumpAndSettle();

        expect(find.text('Soumaya Benali'), findsOneWidget);
        expect(find.text('My Listings'), findsOneWidget);
        expect(find.text('Personal Information'), findsOneWidget);
        expect(find.text('Sign Out'), findsOneWidget);

        // Open Edit Profile modal and update name
        await tester.tap(find.text('Personal Information'));
        await tester.pumpAndSettle();
        expect(find.byType(EditProfileModal), findsOneWidget);

        final editFields = find.descendant(
          of: find.byType(EditProfileModal),
          matching: find.byType(TextFormField),
        );
        await tester.enterText(editFields.at(0), 'Soumaya Mansouri');
        await tester.tap(find.text('Save changes'));
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();

        expect(find.text('Soumaya Mansouri'), findsOneWidget);

        // Sign out returns to guest
        await tester.ensureVisible(find.text('Sign Out'));
        await tester.tap(find.text('Sign Out'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Sign Out'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.text('Create Account'), findsOneWidget);

        authProvider.dispose();
      },
    );
  });

  group('FavouritePage', () {
    testWidgets(
      'filters by tab, updates counts, and transitions to empty state',
      (tester) async {
        final favouritesProvider = FavouritesProvider(
          repository: MockFavouritesRepository(),
        );

        await _pumpLocalizedApp(
          tester,
          FavouritePage(favouritesProvider: favouritesProvider),
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.text('All (3)'), findsOneWidget);
        expect(find.text('Royal Palace Hall'), findsOneWidget);
        expect(find.text('Flower decoration'), findsOneWidget);
        expect(find.text('Wedding dress'), findsOneWidget);

        // Filter Halls -> 1 item
        await tester.tap(find.text('Halls'));
        await tester.pumpAndSettle();
        expect(find.text('Royal Palace Hall'), findsOneWidget);
        expect(find.text('Flower decoration'), findsNothing);

        // Filter Supplies -> 2 items
        await tester.tap(find.text('Supplies'));
        await tester.pumpAndSettle();
        expect(find.text('Flower decoration'), findsOneWidget);
        expect(find.text('Wedding dress'), findsOneWidget);

        // Remove remaining items down to empty state
        await tester.tap(find.text('All (3)'));
        await tester.pumpAndSettle();

        for (var i = 0; i < 3; i++) {
          await tester.tap(find.byIcon(Icons.favorite_rounded).first);
          await tester.pump(const Duration(milliseconds: 250));
          await tester.pumpAndSettle();
        }

        expect(find.text('All (0)'), findsOneWidget);
        expect(find.text('No favourites yet'), findsOneWidget);

        favouritesProvider.dispose();
      },
    );

    testWidgets(
      'renders cleanly on small phone in Arabic RTL without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final favouritesProvider = FavouritesProvider(
          repository: MockFavouritesRepository(),
        );

        await _pumpLocalizedApp(
          tester,
          FavouritePage(favouritesProvider: favouritesProvider),
          startLocale: const Locale('ar'),
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.text('المفضلة'), findsOneWidget);
        expect(find.text('الكل (3)'), findsOneWidget);
        expect(tester.takeException(), isNull);

        favouritesProvider.dispose();
      },
    );
  });

  group('RTL & Small Phone Layout Verification', () {
    testWidgets(
      'SignIn, SignUp, Profile, and EditProfile render without overflow in AR RTL',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final authProvider = AuthProvider(authRepository: MockAuthRepository());

        await _pumpLocalizedApp(
          tester,
          SignInPage(authProvider: authProvider),
          startLocale: const Locale('ar'),
        );
        expect(find.text('مرحباً بعودتك'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _pumpLocalizedApp(
          tester,
          SignUpPage(authProvider: authProvider),
          startLocale: const Locale('ar'),
        );
        expect(find.text('إنشاء حسابك'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _pumpLocalizedApp(
          tester,
          ProfilePage(authProvider: authProvider),
          startLocale: const Locale('ar'),
        );
        expect(find.text('حسابي'), findsOneWidget);
        expect(find.text('إنشاء حساب'), findsOneWidget);
        expect(tester.takeException(), isNull);

        authProvider.authRepository.syncUser(MockAuthRepository.demoProvider);
        await tester.pumpAndSettle();
        expect(find.text('Soumaya Benali'), findsOneWidget);
        expect(find.text('المعلومات الشخصية'), findsOneWidget);
        await tester.tap(find.text('المعلومات الشخصية'));
        await tester.pumpAndSettle();
        expect(find.text('تعديل الملف الشخصي'), findsOneWidget);
        expect(tester.takeException(), isNull);

        authProvider.dispose();
      },
    );
  });
}
