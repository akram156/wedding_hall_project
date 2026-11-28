import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider_resolver.dart';
import 'package:wedding_hall_project/features/auth/utils/auth_validators.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_auth_prompt_link.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_floral_background.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_primary_button.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_screen_header.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_text_field.dart';

/// Sign In screen matching the "SIgn in" Figma frame in "create account and sign in".
///
/// Calls [onSignedIn] on successful authentication, or pops if no callback is supplied.
class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    this.authProvider,
    this.onSignedIn,
    this.onSignUpTap,
    this.onBack,
  });

  final AuthProvider? authProvider;
  final VoidCallback? onSignedIn;
  final VoidCallback? onSignUpTap;
  final VoidCallback? onBack;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  AuthProvider? _resolvedAuthProvider;
  AuthProvider? _ownedAuthProvider;

  AuthProvider get _authProvider => _resolvedAuthProvider!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final found = maybeResolveAuthProvider(context, widget.authProvider);
    if (found != null) {
      _resolvedAuthProvider = found;
    } else {
      _ownedAuthProvider ??= AuthProvider();
      _resolvedAuthProvider = _ownedAuthProvider;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _ownedAuthProvider?.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await _authProvider.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (success) {
      if (widget.onSignedIn != null) {
        widget.onSignedIn!();
      } else {
        Navigator.of(context).maybePop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.65);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          AfrahScreenHeader(
            title: 'auth.signInTitle'.tr(),
            onBack: widget.onBack,
          ),
          Expanded(
            child: AfrahFloralBackground(
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.lg,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - AppSpacing.xl,
                        ),
                        child: ListenableBuilder(
                          listenable: _authProvider,
                          builder: (context, _) {
                            final errorKey = _authProvider.errorKey;
                            return Form(
                              key: _formKey,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _BrandMonogram(
                                    isDark: theme.brightness == Brightness.dark,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    'auth.welcomeBack'.tr(),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.headlineSmall
                                        ?.merge(AppTextStyles.detailsTitle)
                                        .copyWith(color: colorScheme.primary),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    'auth.signInSubtitle'.tr(),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyMedium
                                        ?.merge(AppTextStyles.body)
                                        .copyWith(color: mutedColor),
                                  ),
                                  const SizedBox(height: AppSpacing.xxl),
                                  AfrahTextField(
                                    controller: _emailController,
                                    hintText: 'auth.emailHint'.tr(),
                                    prefixIcon: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    enabled: !_authProvider.isLoading,
                                    validator: AuthValidators.email,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  AfrahTextField(
                                    controller: _passwordController,
                                    hintText: 'auth.passwordHint'.tr(),
                                    prefixIcon: Icons.lock_outline_rounded,
                                    isPassword: true,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    enabled: !_authProvider.isLoading,
                                    validator: AuthValidators.password,
                                    onFieldSubmitted: (_) => _submit(),
                                  ),
                                  if (errorKey != null) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsetsDirectional.all(
                                        AppSpacing.md,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colorScheme.error.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: AppRadius.field,
                                        border: Border.all(
                                          color: colorScheme.error,
                                          width: AppSizes.borderThin,
                                        ),
                                      ),
                                      child: Text(
                                        errorKey.tr(),
                                        style: theme.textTheme.bodySmall
                                            ?.merge(AppTextStyles.caption)
                                            .copyWith(color: colorScheme.error),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.xl),
                                  AfrahPrimaryButton(
                                    label: 'auth.signInButton'.tr(),
                                    isLoading: _authProvider.isLoading,
                                    onPressed: _submit,
                                  ),
                                  if (widget.onSignUpTap != null) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    AfrahAuthPromptLink(
                                      prompt: 'auth.dontHaveAccount'.tr(),
                                      actionText: 'auth.signUpLink'.tr(),
                                      onTap: widget.onSignUpTap!,
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.xxxl),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMonogram extends StatelessWidget {
  const _BrandMonogram({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      isDark
          ? 'assets/images/afrah_logo_dark.png'
          : 'assets/images/afrah_logo.png',
      height: AppSizes.avatarProfile,
      fit: BoxFit.contain,
    );

    return logo;
  }
}
