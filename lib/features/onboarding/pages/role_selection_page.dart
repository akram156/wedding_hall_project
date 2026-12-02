import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/onboarding/widgets/onboarding_backdrop.dart';
import 'package:wedding_hall_project/features/onboarding/widgets/role_option_card.dart';

/// Role selection screen allowing users to continue as Provider or Client.
class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({
    super.key,
    this.onSelectProvider,
    this.onSelectClient,
    this.onSignInTap,
  });

  final VoidCallback? onSelectProvider;
  final VoidCallback? onSelectClient;
  final VoidCallback? onSignInTap;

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
                    'onboarding.startJourneyAs'.tr(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.merge(AppTextStyles.body)
                        .copyWith(color: foreground.withValues(alpha: 0.92)),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.logoSplash * 2,
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: RoleOptionCard(
                              title: 'onboarding.providerTitle'.tr(),
                              subtitle: 'onboarding.providerSubtitle'.tr(),
                              onTap: onSelectProvider,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: RoleOptionCard(
                              title: 'onboarding.clientTitle'.tr(),
                              subtitle: 'onboarding.clientSubtitle'.tr(),
                              onTap: onSelectClient,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextButton(
                    onPressed: onSignInTap,
                    child: Text.rich(
                      TextSpan(
                        text: '${'onboarding.alreadyHaveAccount'.tr()} ',
                        style: theme.textTheme.bodySmall
                            ?.merge(AppTextStyles.caption)
                            .copyWith(color: foreground.withValues(alpha: 0.8)),
                        children: [
                          TextSpan(
                            text: 'onboarding.signInAction'.tr(),
                            style: theme.textTheme.bodySmall
                                ?.merge(AppTextStyles.caption)
                                .copyWith(
                                  color: foreground,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                  decorationColor: foreground,
                                ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
