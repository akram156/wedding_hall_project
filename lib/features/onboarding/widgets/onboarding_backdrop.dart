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
          'assets/images/onboarding_lang_and user_type_bg.png',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.55, 1.0],
              colors: [
                Colors.transparent,
                primaryDark.withValues(alpha: 0.35),
                primaryDark.withValues(alpha: 0.72),
              ],
            ),
          ),
        ),
        SafeArea(child: child),
      ],
    );
  }
}
