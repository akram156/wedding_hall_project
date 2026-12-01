import 'package:flutter/material.dart';

/// Shared dark-tinted romantic venue backdrop used by Language & Role Selection.
class OnboardingBackdrop extends StatelessWidget {
  const OnboardingBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primaryDark = colorScheme.primary;

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/sample_hall.png',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                primaryDark.withValues(alpha: 0.45),
                primaryDark.withValues(alpha: 0.78),
                primaryDark.withValues(alpha: 0.94),
              ],
            ),
          ),
        ),
        SafeArea(child: child),
      ],
    );
  }
}
