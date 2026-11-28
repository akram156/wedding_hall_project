import 'package:flutter/material.dart';

/// Full-screen background displaying the Figma floral border asset matched
/// to the active light or dark theme.
class AfrahFloralBackground extends StatelessWidget {
  const AfrahFloralBackground({super.key, required this.child});

  final Widget child;

  static const String _lightAsset = 'assets/images/floral_bg_light.png';
  static const String _darkAsset = 'assets/images/floral_bg_dark.png';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Image.asset(
              isDark ? _darkAsset : _lightAsset,
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              excludeFromSemantics: true,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
