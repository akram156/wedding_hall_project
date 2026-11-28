import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider_resolver.dart';
import 'package:wedding_hall_project/features/auth/utils/auth_validators.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_avatar.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_primary_button.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_text_field.dart';
import 'package:wedding_hall_project/features/profile/repositories/profile_repository.dart';

/// Bottom sheet modal for editing the signed-in user's profile details.
///
/// Matches the "edit account" Figma frame (`367:4636`).
class EditProfileModal extends StatefulWidget {
  const EditProfileModal({
    super.key,
    required this.authProvider,
    this.profileRepository,
  });

  final AuthProvider authProvider;
  final ProfileRepository? profileRepository;

  /// Opens [EditProfileModal] as a keyboard-safe modal bottom sheet.
  ///
  /// Returns `true` when changes were saved successfully.
  static Future<bool?> show(
    BuildContext context, {
    AuthProvider? authProvider,
    ProfileRepository? profileRepository,
  }) {
    final resolved = maybeResolveAuthProvider(context, authProvider);
    if (resolved == null || resolved.currentUser == null) {
      return Future<bool?>.value(false);
    }

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => EditProfileModal(
        authProvider: resolved,
        profileRepository: profileRepository,
      ),
    );
  }

  @override
  State<EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<EditProfileModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final user = widget.authProvider.currentUser;
    _fullNameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await widget.authProvider.updateProfile(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
    );
    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: AppRadius.bottomSheet,
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.bottomSheetPadding,
            AppSpacing.lg,
            AppSpacing.bottomSheetPadding,
            AppSpacing.bottomSheetPadding,
          ),
          child: ListenableBuilder(
            listenable: widget.authProvider,
            builder: (context, _) {
              final auth = widget.authProvider;
              final errorKey = auth.errorKey;
              return Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: AppSpacing.xxxl),
                        Expanded(
                          child: Text(
                            'profile.editProfileTitle'.tr(),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall
                                ?.merge(AppTextStyles.detailsTitle)
                                .copyWith(color: colorScheme.primary),
                          ),
                        ),
                        IconButton(
                          onPressed: auth.isLoading
                              ? null
                              : () => Navigator.of(context).pop(false),
                          tooltip: 'common.close'.tr(),
                          icon: Icon(
                            Icons.close,
                            color: colorScheme.primary,
                            size: AppSizes.iconMd,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AfrahAvatar(
                      size: AppSizes.avatarProfile + AppSpacing.xxl,
                      showRing: true,
                      avatarUrl: auth.currentUser?.avatarUrl,
                      onEditTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('auth.avatarPickerComingSoon'.tr()),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AfrahTextField(
                      controller: _fullNameController,
                      hintText: 'profile.fullNameHint'.tr(),
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      enabled: !auth.isLoading,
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
                      enabled: !auth.isLoading,
                      validator: AuthValidators.email,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AfrahTextField(
                      controller: _phoneController,
                      hintText: 'auth.phoneHint'.tr(),
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      enabled: !auth.isLoading,
                      validator: AuthValidators.algerianPhone,
                      onFieldSubmitted: (_) => _save(),
                    ),
                    if (errorKey != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: colorScheme.error.withValues(alpha: 0.1),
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
                      label: 'profile.saveChangesButton'.tr(),
                      isLoading: auth.isLoading,
                      onPressed: _save,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
