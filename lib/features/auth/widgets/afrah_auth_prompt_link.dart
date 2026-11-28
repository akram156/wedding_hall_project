import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Centered inline prompt link used at the bottom of Sign In and Sign Up forms
/// (e.g. "Already have an account? Sign In").
class AfrahAuthPromptLink extends StatefulWidget {
  const AfrahAuthPromptLink({
    super.key,
    required this.prompt,
    required this.actionText,
    required this.onTap,
  });

  final String prompt;
  final String actionText;
  final VoidCallback onTap;

  @override
  State<AfrahAuthPromptLink> createState() => _AfrahAuthPromptLinkState();
}

class _AfrahAuthPromptLinkState extends State<AfrahAuthPromptLink> {
  late final TapGestureRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = TapGestureRecognizer()..onTap = widget.onTap;
  }

  @override
  void didUpdateWidget(covariant AfrahAuthPromptLink oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onTap != widget.onTap) {
      _recognizer.onTap = widget.onTap;
    }
  }

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.6);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
      child: Center(
        child: Text.rich(
          TextSpan(
            text: '${widget.prompt} ',
            style: theme.textTheme.bodySmall
                ?.merge(AppTextStyles.caption)
                .copyWith(color: mutedColor),
            children: [
              TextSpan(
                text: widget.actionText,
                recognizer: _recognizer,
                style: theme.textTheme.bodySmall
                    ?.merge(AppTextStyles.caption)
                    .copyWith(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: colorScheme.secondary,
                    ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
