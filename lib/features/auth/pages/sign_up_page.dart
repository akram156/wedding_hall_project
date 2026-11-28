import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider_resolver.dart';
import 'package:wedding_hall_project/features/auth/utils/auth_validators.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_auth_prompt_link.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_avatar.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_floral_background.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_primary_button.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_screen_header.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_text_field.dart';

/// Sign Up (Create your account) screen matching the "Create Account" Figma frame.
///
/// Registers a provider account and invokes [onRegistered] on success.
class SignUpPage extends StatefulWidget {
  const SignUpPage({
    super.key,
    this.authProvider,
    this.onRegistered,
    this.onSignInTap,
    this.onBack,
  });

  final AuthProvider? authProvider;
  final VoidCallback? onRegistered;
  final VoidCallback? onSignInTap;
  final VoidCallback? onBack;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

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
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _ownedAuthProvider?.dispose();
    super.dispose();
  }

  void _onEditAvatarTap() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('auth.avatarPickerComingSoon'.tr())));
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await _authProvider.signUp(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (success) {
      if (widget.onRegistered != null) {
        widget.onRegistered!();
      } else {
        Navigator.of(context).maybePop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          AfrahScreenHeader(
            title: 'auth.createAccountTitle'.tr(),
            onBack: widget.onBack,
          ),
          Expanded(
            child: AfrahFloralBackground(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.lg,
                  ),
                  child: ListenableBuilder(
                    listenable: _authProvider,
                    builder: (context, _) {
                      final errorKey = _authProvider.errorKey;
                      return Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            AfrahAvatar(
                              size: AppSizes.avatarProfile + AppSpacing.xxl,
                              showRing: true,
                              onEditTap: _onEditAvatarTap,
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            AfrahTextField(
                              controller: _firstNameController,
                              hintText: 'auth.firstNameHint'.tr(),
                              prefixIcon: Icons.person_outline_rounded,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.givenName],
                              enabled: !_authProvider.isLoading,
                              validator: AuthValidators.requiredField,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AfrahTextField(
                              controller: _lastNameController,
                              hintText: 'auth.lastNameHint'.tr(),
                              prefixIcon: Icons.person_outline_rounded,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.familyName],
                              enabled: !_authProvider.isLoading,
                              validator: AuthValidators.requiredField,
                            ),
                            const SizedBox(height: AppSpacing.md),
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
                              controller: _phoneController,
                              hintText: 'auth.phoneHint'.tr(),
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [
                                AutofillHints.telephoneNumber,
                              ],
                              enabled: !_authProvider.isLoading,
                              validator: AuthValidators.algerianPhone,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AfrahTextField(
                              controller: _passwordController,
                              hintText: 'auth.passwordHint'.tr(),
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                              enabled: !_authProvider.isLoading,
                              validator: AuthValidators.password,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AfrahTextField(
                              controller: _confirmPasswordController,
                              hintText: 'auth.confirmPasswordHint'.tr(),
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              textInputAction: TextInputAction.done,
                              enabled: !_authProvider.isLoading,
                              validator: (value) =>
                                  AuthValidators.confirmPassword(
                                    value,
                                    _passwordController.text,
                                  ),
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
                              label: 'auth.registerButton'.tr(),
                              isLoading: _authProvider.isLoading,
                              onPressed: _submit,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AfrahAuthPromptLink(
                              prompt: 'auth.alreadyHaveAccount'.tr(),
                              actionText: 'auth.signInLink'.tr(),
                              onTap:
                                  widget.onSignInTap ??
                                  () => Navigator.of(context).maybePop(),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
