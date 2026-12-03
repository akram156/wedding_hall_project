import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wedding_hall_project/core/theme/app_theme.dart';
import 'package:wedding_hall_project/core/theme/theme_provider.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/auth/repositories/mock_auth_repository.dart';
import 'package:wedding_hall_project/features/favourites/providers/favourites_provider.dart';
import 'package:wedding_hall_project/features/listings/models/listing_model.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';
import 'package:wedding_hall_project/features/listings/repositories/mock_listings_repository.dart';
import 'package:wedding_hall_project/pages/listing.dart';
import 'package:wedding_hall_project/pages/publishHall.dart';
import 'package:wedding_hall_project/pages/publishSupply.dart';

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  static final Map<String, Map<String, dynamic>> _cache = {};

  static Future<void> preload() async {
    for (final code in ['en', 'ar', 'fr']) {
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
  AuthProvider? authProvider,
  ListingsProvider? listingsProvider,
  Locale startLocale = const Locale('en'),
}) async {
  final auth = authProvider ?? AuthProvider();
  final listings = listingsProvider ?? ListingsProvider();

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
      path: 'assets/translations',
      assetLoader: const _TestAssetLoader(),
      fallbackLocale: const Locale('en'),
      startLocale: startLocale,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: listings),
          ChangeNotifierProvider(create: (_) => FavouritesProvider()),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme: AppTheme.lightTheme,
            home: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await _TestAssetLoader.preload();
  });

  test('MockListingsRepository & ListingsProvider support CRUD and P5 BMW asset', () async {
    final repo = MockListingsRepository();
    final provider = ListingsProvider(repository: repo);

    await provider.loadSupplies();
    final bmw = provider.supplies.firstWhere((s) => s.id == 'supply-bmw-burgundy');
    expect(bmw.primaryImage, 'assets/images/supply-bmw-burgundy.png');

    await provider.loadProviderListings('provider_001');
    final initialHallCount = provider.providerHalls.length;
    expect(initialHallCount, greaterThan(0));

    final created = await provider.createListing(
      const ListingModel(
        id: 'hall-test-new',
        type: ListingType.hall,
        titleEn: 'Test Hall',
        titleAr: 'قاعة تجريبية',
        wilayaEn: 'Algiers',
        wilayaAr: 'الجزائر',
        communeEn: 'Hydra',
        communeAr: 'حيدرة',
        addressEn: 'Hydra, Algiers',
        addressAr: 'حيدرة، الجزائر',
        priceDz: 120000,
        imageAssets: ['assets/images/sample_hall.png'],
        descriptionEn: 'Spacious hall',
        descriptionAr: 'قاعة واسعة',
        phone: '0554616592',
        whatsapp: '0554616592',
        guestCapacity: 250,
        ownerId: 'provider_001',
      ),
    );

    expect(provider.providerHalls.length, initialHallCount + 1);
    expect(provider.providerHalls.first.id, created.id);

    await provider.updateListing(created.copyWith(priceDz: 150000));
    expect(
      provider.providerHalls.firstWhere((h) => h.id == created.id).priceDz,
      150000,
    );

    await provider.deleteListing(created.id, ownerId: 'provider_001');
    expect(provider.providerHalls.length, initialHallCount);
  });

  testWidgets('My Listings guards guest users', (tester) async {
    final guestAuth = AuthProvider();
    await _pumpLocalizedApp(tester, const Listing(), authProvider: guestAuth);
    expect(find.text('Provider account required'), findsOneWidget);
  });

  testWidgets('My Listings allows provider delete confirmation', (
    tester,
  ) async {
    final providerAuth = AuthProvider(
      authRepository: MockAuthRepository(
        initialUser: MockAuthRepository.demoProvider,
      ),
    );
    final listings = ListingsProvider(repository: MockListingsRepository());

    await _pumpLocalizedApp(
      tester,
      const Listing(),
      authProvider: providerAuth,
      listingsProvider: listings,
    );

    expect(find.text('Royal Palace Hall'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete listing').first);
    await tester.pumpAndSettle();

    expect(find.text('Delete listing?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();

    expect(find.text('Listing deleted'), findsOneWidget);
    expect(find.text('Royal Palace Hall'), findsNothing);
  });

  testWidgets('PublishHall validates required fields before advancing', (
    tester,
  ) async {
    await _pumpLocalizedApp(tester, const PublishHall());

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('This field is required'), findsWidgets);
  });

  testWidgets('PublishSupply renders French locale cleanly without errors', (
    tester,
  ) async {
    await _pumpLocalizedApp(
      tester,
      const PublishSupply(),
      startLocale: const Locale('fr'),
    );

    expect(find.text('Publier votre annonce'), findsOneWidget);
    expect(find.text('Suivant'), findsOneWidget);
  });
}
