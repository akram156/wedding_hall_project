import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/core/theme/theme_provider.dart';
import 'package:wedding_hall_project/features/home/pages/home_page.dart';
import 'package:wedding_hall_project/features/listings/models/listing_filter.dart';
import 'package:wedding_hall_project/features/listings/pages/hall_details_page.dart';
import 'package:wedding_hall_project/features/listings/pages/halls_listing_page.dart';
import 'package:wedding_hall_project/features/listings/pages/supplies_listing_page.dart';
import 'package:wedding_hall_project/features/listings/pages/supply_details_page.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/listings/repositories/mock_listings_repository.dart';
import 'package:wedding_hall_project/features/onboarding/pages/language_selection_page.dart';
import 'package:wedding_hall_project/features/onboarding/pages/role_selection_page.dart';
import 'package:wedding_hall_project/features/onboarding/pages/splash_page.dart';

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
              darkTheme: AppTheme.darkTheme,
              home: child,
            ),
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/shared_preferences'),
          (call) async => call.method == 'getAll' ? <String, dynamic>{} : true,
        );
    await EasyLocalization.ensureInitialized();
    await _TestAssetLoader.preload();
  });

  testWidgets(
    'Splash, Language, and Role selection trigger callbacks cleanly',
    (tester) async {
      var splashDone = false;
      await _pumpLocalizedApp(
        tester,
        SplashPage(
          delay: const Duration(milliseconds: 50),
          onComplete: () => splashDone = true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      expect(splashDone, isTrue);

      Locale? selectedLocale;
      await _pumpLocalizedApp(
        tester,
        LanguageSelectionPage(
          onLanguageSelected: (locale) => selectedLocale = locale,
        ),
      );
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(selectedLocale, const Locale('en'));

      await tester.tap(find.text('French'));
      await tester.pumpAndSettle();
      expect(
        find.text('French language support is coming soon.'),
        findsOneWidget,
      );

      var role = '';
      await _pumpLocalizedApp(
        tester,
        RoleSelectionPage(
          onSelectProvider: () => role = 'provider',
          onSelectClient: () => role = 'client',
          onSignInTap: () => role = 'signin',
        ),
      );
      await tester.tap(find.text('Provider'));
      expect(role, 'provider');
      await tester.tap(find.text('Client'));
      expect(role, 'client');
    },
  );

  testWidgets('HomePage renders featured halls/supplies and triggers see all', (
    tester,
  ) async {
    var sawHalls = false;
    var sawSupplies = false;
    final provider = ListingsProvider(
      repository: MockListingsRepository(latency: Duration.zero),
    );

    await _pumpLocalizedApp(
      tester,
      HomePage(
        listingsProvider: provider,
        onSeeAllHalls: () => sawHalls = true,
        onSeeAllSupplies: () => sawSupplies = true,
      ),
    );

    expect(find.text('Featured Halls'), findsOneWidget);
    expect(find.text('Featured Supplies'), findsOneWidget);
    expect(find.text('Royal Palace Hall'), findsOneWidget);

    final seeAllButtons = find.text('see all');
    await tester.tap(seeAllButtons.first);
    expect(sawHalls, isTrue);

    await tester.ensureVisible(seeAllButtons.last);
    await tester.tap(seeAllButtons.last);
    expect(sawSupplies, isTrue);
  });

  testWidgets(
    'HallsListingPage supports live search, filter sheet, empty state & reset',
    (tester) async {
      final provider = ListingsProvider(
        repository: MockListingsRepository(latency: Duration.zero),
      );

      await _pumpLocalizedApp(
        tester,
        HallsListingPage(listingsProvider: provider),
      );

      expect(find.text('Royal Palace Hall'), findsOneWidget);
      expect(find.text('El Bahia Grand Hall'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Oran');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text('El Bahia Grand Hall'), findsOneWidget);
      expect(find.text('Royal Palace Hall'), findsNothing);

      await tester.enterText(find.byType(TextField), 'NoSuchHallXYZ');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text('No halls found'), findsOneWidget);
      expect(find.text('Clear filters'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Royal Palace Hall'), findsOneWidget);

      await provider.loadHalls(
        filter: const ListingFilter(wilayaEn: 'Oran', minCapacity: 350),
      );
      await tester.pumpAndSettle();
      expect(find.text('El Bahia Grand Hall'), findsOneWidget);
      expect(find.text('Royal Palace Hall'), findsNothing);
    },
  );

  testWidgets('SuppliesListingPage renders supplies and empty state', (
    tester,
  ) async {
    final provider = ListingsProvider(
      repository: MockListingsRepository(latency: Duration.zero),
    );

    await _pumpLocalizedApp(
      tester,
      SuppliesListingPage(listingsProvider: provider),
    );

    expect(find.text('Flower decoration'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'NoSuchSupplyXYZ');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('No supplies found'), findsOneWidget);
  });

  testWidgets(
    'HallDetailsPage and SupplyDetailsPage render specific sections',
    (tester) async {
      final repo = MockListingsRepository(latency: Duration.zero);
      final hall = (await repo.getListingById('hall-palace-fetes'))!;
      final supply = (await repo.getListingById('supply-bmw-burgundy'))!;

      await _pumpLocalizedApp(tester, HallDetailsPage(listing: hall));
      expect(find.text('Palace des fetes'), findsOneWidget);
      expect(find.text('About this hall'), findsOneWidget);
      expect(find.text('Separate rooms'), findsOneWidget);
      expect(find.text('Availability calendar'), findsOneWidget);
      expect(find.text('Phone'), findsOneWidget);
      expect(find.text('Whatsapp'), findsOneWidget);

      await _pumpLocalizedApp(tester, SupplyDetailsPage(listing: supply));
      expect(find.text('BMW burgundy'), findsOneWidget);
      expect(find.text('About this supply'), findsOneWidget);
      expect(find.text('Delivery available'), findsOneWidget);
    },
  );

  testWidgets(
    'Arabic RTL renders cleanly on 320x568 small phone without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockListingsRepository(latency: Duration.zero);
      final hall = (await repo.getListingById('hall-palace-fetes'))!;
      final supply = (await repo.getListingById('supply-bmw-burgundy'))!;

      final screens = <Widget>[
        const SplashPage(),
        const LanguageSelectionPage(),
        const RoleSelectionPage(),
        HomePage(listingsProvider: ListingsProvider(repository: repo)),
        HallsListingPage(listingsProvider: ListingsProvider(repository: repo)),
        SuppliesListingPage(
          listingsProvider: ListingsProvider(repository: repo),
        ),
        HallDetailsPage(listing: hall),
        SupplyDetailsPage(listing: supply),
      ];

      for (final screen in screens) {
        await _pumpLocalizedApp(
          tester,
          screen,
          startLocale: const Locale('ar'),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
