import 'package:circle_nav_bar/circle_nav_bar.dart';
import 'package:flutter/material.dart';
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
      bottomNavigationBar: CircleNavBar(
        activeIndex: currentPage,
        onTap: (index) {
          setState(() {
            currentPage = index;
          });
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
          );
        },
        height: 65,
        circleWidth: 52,
        color: theme.bottomNavigationBarTheme.backgroundColor ??
            theme.scaffoldBackgroundColor,
        circleColor: colorScheme.primary,
        cornerRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(25),
          bottomLeft: Radius.circular(25),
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
          Icon(Icons.storefront_rounded, color: colorScheme.secondary, size: 24),
          Icon(Icons.chair, color: colorScheme.secondary, size: 24),
          Icon(Icons.home_rounded, color: colorScheme.secondary, size: 24),
          Icon(Icons.favorite, color: colorScheme.secondary, size: 24),
          Icon(Icons.account_circle, color: colorScheme.secondary, size: 24),
        ],
        levels: const ['Halls', 'Supplies', 'Home', 'Favourite', 'Profile'],
        activeLevelsStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: colorScheme.primary,
        ),
        inactiveLevelsStyle: TextStyle(
          fontSize: 11,
          color: colorScheme.secondary,
        ),
      ),
    );
  }
}
