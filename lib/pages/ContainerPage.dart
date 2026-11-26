import 'package:circle_nav_bar/circle_nav_bar.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/pages/Favoutite.dart';
import 'package:wedding_hall_project/pages/Halls.dart';
import 'package:wedding_hall_project/pages/Home.dart';
import 'package:wedding_hall_project/pages/Profile.dart';
import 'package:wedding_hall_project/pages/Supplies.dart';

class ContainerPage extends StatefulWidget {
  const ContainerPage({super.key});

  @override
  State<ContainerPage> createState() => _ContainerPageState();
}

class _ContainerPageState extends State<ContainerPage> {
  int currentPage = 2; // Default to 'Home' as shown in Figma
  late final PageController _pageController;

  final List<Widget> pages = const [
    HallsPage(),
    SuppliesPage(),
    HomePage(),
    FavouritePage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: pages,
      ),
      bottomNavigationBar: Directionality(
        textDirection: TextDirection.ltr,
        child: CircleNavBar(
          activeIndex: currentPage,
          onTap: (index) {
            setState(() {
              currentPage = index;
            });
            _pageController.animateToPage(
              index,
              duration: AppDurations.normal,
              curve: Curves.easeInOut,
            );
          },
          height: AppSizes.bottomNavHeight,
          circleWidth: 52,
          color: theme.bottomNavigationBarTheme.backgroundColor ??
              theme.scaffoldBackgroundColor,
          circleColor: colorScheme.primary,
          cornerRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadius.xs),
            topRight: Radius.circular(AppRadius.xs),
            bottomRight: Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(AppRadius.lg),
          ),
          shadowColor: colorScheme.primary.withAlpha(60),
          circleShadowColor: colorScheme.primary.withAlpha(100),
          elevation: 7,
          activeIcons: const [
            Icon(Icons.storefront_rounded, color: Colors.white, size: 26),
            Icon(Icons.chair, color: Colors.white, size: 26),
            Icon(Icons.home_rounded, color: Colors.white, size: 26),
            Icon(Icons.favorite, color: Colors.white, size: 26),
            Icon(Icons.account_circle, color: Colors.white, size: 26),
          ],
          inactiveIcons: [
            Icon(Icons.storefront_rounded, color: colorScheme.secondary, size: AppSizes.iconMd),
            Icon(Icons.chair, color: colorScheme.secondary, size: AppSizes.iconMd),
            Icon(Icons.home_rounded, color: colorScheme.secondary, size: AppSizes.iconMd),
            Icon(Icons.favorite, color: colorScheme.secondary, size: AppSizes.iconMd),
            Icon(Icons.account_circle, color: colorScheme.secondary, size: AppSizes.iconMd),
          ],
          levels: [
            'nav.halls'.tr(),
            'nav.supplies'.tr(),
            'nav.home'.tr(),
            'nav.favourite'.tr(),
            'nav.profile'.tr(),
          ],
          activeLevelsStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
          inactiveLevelsStyle: const TextStyle(
            fontSize: 11,
            color: Colors.transparent,
          ),
        ),
      ),
    );
  }
}
