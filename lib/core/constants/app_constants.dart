import 'package:flutter/material.dart';

/// Afrah layout constants (colors live in AppTheme).
/// Radius/spacing/sizes are estimated from the Figma screenshots on a ~390dp
/// frame, snapped to an 8pt grid. Verify in Figma Dev Mode and tweak.

// ───────────────────────── SPACING ─────────────────────────
class AppSpacing {
  AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  // Additional form and publishing layout values used by legacy screens.
  static const double s5 = 5;
  static const double s6 = 6;
  static const double s7 = 7;
  static const double s10 = 10;
  static const double s14 = 14;
  static const double s15 = 15;
  static const double s18 = 18;
  static const double s20 = 20;
  static const double s30 = 30;
  static const double s40 = 40;
  static const double s50 = 50;
  static const double s60 = 60;
  static const double s80 = 80;
  static const double s90 = 90;
  // Legacy screen spacing values retained in the central scale.
  static const double s0 = 0;

  static const double screenH = 16; // horizontal page padding
  static const double screenV = 16;
  static const double sectionGap = 24; // between sections (Featured Halls...)
  static const double listItemGap = 12; // between listing cards
  static const double fieldGap = 16; // between form fields
  static const double cardPadding = 8; // inside listing card
  static const double cardContentGap = 4; // between text lines in a card
  static const double imageTextGap = 12; // card image -> text
  static const double bottomSheetPadding = 24;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenH,
    vertical: screenV,
  );
  static const EdgeInsets cardInsets = EdgeInsets.all(cardPadding);
  static const EdgeInsets fieldInsets = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 14,
  );
  static const EdgeInsets buttonInsets = EdgeInsets.symmetric(
    horizontal: 24,
    vertical: 14,
  );
  static const EdgeInsets chipInsets = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 6,
  );
}

// ───────────────────────── RADIUS ─────────────────────────
class AppRadius {
  AppRadius._();

  static const double xs = 8;
  static const double sm = 12; // listing image, small tags
  static const double md = 16; // cards, calendar box, input fields
  static const double lg = 24; // dialogs, hero banner bottom corners
  static const double xl = 28; // bottom-sheet top corners
  static const double pill = 999; // buttons, search bar, chips, tabs
  static const double fieldSmall = 10;
  static const double thumbnail = 11;
  static const double cardLarge = 20;
  static const double heroBottom = 44;

  static const BorderRadius card = BorderRadius.all(Radius.circular(md));
  static const BorderRadius image = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius field = BorderRadius.all(Radius.circular(md));
  static const BorderRadius button = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius dialog = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius bottomSheet = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
  static const BorderRadius heroBanner = BorderRadius.vertical(
    bottom: Radius.circular(heroBottom),
  );
}

// ───────────────────────── SIZES ─────────────────────────
class AppSizes {
  AppSizes._();

  // Components
  static const double buttonHeight = 52;
  static const double fieldHeight = 52;
  static const double searchBarHeight = 44;
  static const double filterButton = 40; // round filter icon next to search
  static const double fab = 56;
  static const double bottomNavHeight = 64;
  static const double appBarHeight = 56;
  static const double appBarElevation = 4;
  static const double formActionButtonHeight = 50;
  static const double publicationButtonHeight = 54;
  static const double zero = 0;
  static const double tabBarHeight = 44; // All / Halls / Supplies segmented

  // Listing card (list view)
  static const double listCardHeight = 120;
  static const double listCardImageWidth = 96;
  static const double listCardImageHeight = 104;

  // Details screen
  static const double detailsImageHeight = 260;
  static const double mapHeight = 140;
  static const double calendarDay = 32;

  // Icons
  static const double iconXs = 12; // location / guests mini icons in cards
  static const double iconSm = 16;
  static const double iconMd = 24; // default, nav bar
  static const double iconLg = 32;

  // Avatar / illustrations
  static const double avatarProfile = 96;
  static const double avatarEditBadge = 28;
  static const double emptyStateIllustration = 140;
  static const double successCircle = 80;
  static const double logoSplash = 160;

  // Borders
  static const double borderThin = 1;
  static const double borderSelected = 2; // selected "new hall/supply" tile
  static const double stepBarHeight = 3; // publish-steps progress bar
  static const double progressBarHeight = 2;
  static const double formImageHeight = 110;
  static const double formImageHeightLarge = 115;
  static const double formImageStripHeight = 75;
  static const double formImageStripWidth = 85;
  static const double formImageButtonHeight = 48;
  static const double listingCardImageWidthLegacy = 108;
  static const double listingCardImageHeightLegacy = 129;
  static const double listingChoiceWidth = 90;
  static const double listingChoiceHeight = 108;
  static const double formControlWidth = 60;
  static const double successIcon = 40;
  static const double smallIcon = 14;
  static const double mediumSmallIcon = 20;
  static const double imageActionIcon = 27;
  static const double imageActionIconLarge = 28;
  static const double largeIcon = 35;
  static const double removeAvatarRadius = 11;
  static const double removeIcon = 14;
  static const double imageThumbnailRadius = 11;

  // Legacy publishing and listing component dimensions.
  static const double d1 = 1;
  static const double d2 = 2;
  static const double d4 = 4;
  static const double d6 = 6;
  static const double d7 = 7;
  static const double d8 = 8;
  static const double d11 = 11;
  static const double d12 = 12;
  static const double d14 = 14;
  static const double d15 = 15;
  static const double d18 = 18;
  static const double d20 = 20;
  static const double d27 = 27;
  static const double d28 = 28;
  static const double d30 = 30;
  static const double d35 = 35;
  static const double d40 = 40;
  static const double d44 = 44;
  static const double d48 = 48;
  static const double d50 = 50;
  static const double d75 = 75;
  static const double d80 = 80;
  static const double d85 = 85;
  static const double d90 = 90;
  static const double d95 = 95;
  static const double d108 = 108;
  static const double d110 = 110;
  static const double d115 = 115;
  static const double d129 = 129;
}

// ───────────────────────── SHADOWS ─────────────────────────
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x14501012), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> bottomNav = [
    BoxShadow(color: Color(0x0F501012), blurRadius: 12, offset: Offset(0, -2)),
  ];
}

// ───────────────────────── TYPOGRAPHY ─────────────────────────
class AppFonts {
  AppFonts._();

  static const String latin = 'Inter'; // English + French
  static const String arabic = 'Tajawal'; // Arabic
  // Logo font (San de More) is only used in the logo: use the logo asset.

  /// Pick font by locale code ('ar', 'fr', 'en').
  static String forLocale(String code) => code == 'ar' ? arabic : latin;
}

/// Sizes and weights only. Colors come from the theme (ColorScheme).
class AppTextStyles {
  AppTextStyles._();

  static const double fsCaption = 10; // nav labels
  static const double fsSmall = 12; // location, guests, hints
  static const double fsBody = 14;
  static const double fsBodyLg = 16; // listing name, buttons, price
  static const double fsTitle = 18; // app bar / screen titles
  static const double fsHeadline = 24; // details title, "Welcome Back"
  static const double fsDisplay = 28; // hero text
  static const double fsLabel = 13;
  static const double fsAppBar = 20;
  static const double fsAppBarLarge = 22;
  static const double fsPrice = 17;
  static const double fs25 = 25;
  static const FontWeight weightRegular = FontWeight.w400;
  static const FontWeight weightMedium = FontWeight.w500;
  static const FontWeight weightSemiBold = FontWeight.w600;
  static const FontWeight weightBold = FontWeight.w700;
  static const FontWeight weightBlack = FontWeight.w900;

  static const TextStyle screenTitle = TextStyle(
    fontSize: fsTitle,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle detailsTitle = TextStyle(
    fontSize: fsHeadline,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle sectionTitle = TextStyle(
    fontSize: fsBody,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle listingName = TextStyle(
    fontSize: fsBodyLg,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle price = TextStyle(
    fontSize: fsBodyLg,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle body = TextStyle(
    fontSize: fsBody,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle caption = TextStyle(
    fontSize: fsSmall,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle navLabel = TextStyle(
    fontSize: fsCaption,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle button = TextStyle(
    fontSize: fsBodyLg,
    fontWeight: FontWeight.w600,
  );
}

// ───────────────────────── MOTION ─────────────────────────
class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
}

class AppOpacity {
  AppOpacity._();

  static const double subtleBorder = 0.3;
  static const double appBarShadow = 0.15;
  static const double hint = 0.55;
}
