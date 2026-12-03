import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Initial Afrah splash/welcome screen with floral background, logo, and tagline.
///
/// Automatically triggers [onComplete] after [delay] and supports tap-to-continue.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.onComplete,
    this.delay = const Duration(seconds: 2),
  });

  final VoidCallback? onComplete;
  final Duration delay;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    if (widget.onComplete != null) {
      _timer = Timer(widget.delay, _triggerComplete);
    }
  }

  void _triggerComplete() {
    if (_completed || !mounted) return;
    _completed = true;
    widget.onComplete?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? colorScheme.surfaceContainerHighest
          : theme.scaffoldBackgroundColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _triggerComplete,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 0,
              right: 0,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/image copy.png',
                  width: AppSizes.detailsImageHeight,
                  fit: BoxFit.contain,
                  alignment: Alignment.topRight,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/image.png',
                  width: AppSizes.detailsImageHeight,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomLeft,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: AppSpacing.screenPadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        isDark
                            ? 'assets/images/afrah_wordmark_dark.png'
                            : 'assets/images/afrah_wordmark.png',
                        width: AppSizes.logoSplash + AppSpacing.xxl,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'onboarding.tagline'.tr(),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium
                            ?.merge(AppTextStyles.body)
                            .copyWith(
                              color: colorScheme.primary.withValues(
                                alpha: 0.85,
                              ),
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SizedBox(
                        width: AppSizes.logoSplash,
                        child: Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.45,
                                ),
                                thickness: AppSizes.borderThin,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                              child: Icon(
                                Icons.diamond,
                                size: AppSizes.iconXs,
                                color: colorScheme.primary,
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.45,
                                ),
                                thickness: AppSizes.borderThin,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
