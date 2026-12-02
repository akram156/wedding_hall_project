import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/onboarding/widgets/language_option_button.dart';
import 'package:wedding_hall_project/features/onboarding/widgets/onboarding_backdrop.dart';

/// Language picker screen shown during onboarding (`ar`, `fr`, `en`).
class LanguageSelectionPage extends StatelessWidget {
  const LanguageSelectionPage({super.key, this.onLanguageSelected});

  final ValueChanged<Locale>? onLanguageSelected;

  Future<void> _selectLocale(BuildContext context, Locale locale) async {
    final supported = context.supportedLocales.any(
      (item) => item.languageCode == locale.languageCode,
    );
    if (!supported) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('profile.frenchComingSoon'.tr())));
      return;
    }
    await context.setLocale(locale);
    onLanguageSelected?.call(locale);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onPrimary;

    return Scaffold(
      body: OnboardingBackdrop(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpacing.xxl,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Image.asset(
                    'assets/images/afrah_wordmark_dark.png',
                    width: AppSizes.logoSplash - AppSpacing.lg,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'onboarding.chooseLanguage'.tr(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.merge(AppTextStyles.body)
                        .copyWith(color: foreground.withValues(alpha: 0.92)),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth:
                          AppSizes.logoSplash + AppSpacing.xxxl + AppSpacing.xl,
                    ),
                    child: Column(
                      children: [
                        LanguageOptionButton(
                          label: 'onboarding.langArabic'.tr(),
                          flagAsset: 'assets/images/flag_ar.png',
                          onTap: () =>
                              _selectLocale(context, const Locale('ar')),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        LanguageOptionButton(
                          label: 'onboarding.langFrench'.tr(),
                          flagAsset: 'assets/images/flag_fr.png',
                          onTap: () =>
                              _selectLocale(context, const Locale('fr')),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        LanguageOptionButton(
                          label: 'onboarding.langEnglish'.tr(),
                          flagAsset: 'assets/images/flag_en.png',
                          onTap: () =>
                              _selectLocale(context, const Locale('en')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
