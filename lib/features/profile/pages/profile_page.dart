import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/theme_provider.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_in_page.dart';
import 'package:wedding_hall_project/features/auth/pages/sign_up_page.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider_resolver.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_avatar.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_primary_button.dart';
import 'package:wedding_hall_project/features/auth/widgets/afrah_screen_header.dart';
import 'package:wedding_hall_project/features/profile/pages/edit_profile_modal.dart';
import 'package:wedding_hall_project/features/profile/repositories/profile_repository.dart';
import 'package:wedding_hall_project/features/profile/widgets/profile_menu_row.dart';

/// Profile screen supporting Guest (visitor), Logged-in Provider, and inline
/// expandable Language switcher states matching the Figma "profile states" frames.
///
/// Does NOT render a bottom navigation bar (`CircleNavBar` lives in `ContainerPage`).
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.authProvider,
    this.profileRepository,
    this.onCreateAccountTap,
    this.onSignInTap,
    this.onOpenMyListings,
    this.onGoToFavourites,
    this.onBack,
    this.showBackButton = true,
  });

  final AuthProvider? authProvider;
  final ProfileRepository? profileRepository;
  final VoidCallback? onCreateAccountTap;
  final VoidCallback? onSignInTap;
  final VoidCallback? onOpenMyListings;
  final VoidCallback? onGoToFavourites;
  final VoidCallback? onBack;
  final bool showBackButton;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLanguageExpanded = false;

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
    _ownedAuthProvider?.dispose();
    super.dispose();
  }

  String _currentLanguageLabel(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return 'profile.langArabic'.tr();
      case 'fr':
        return 'profile.langFrench'.tr();
      default:
        return 'profile.langEnglish'.tr();
    }
  }

  void _openSignUpFlow() {
    if (widget.onCreateAccountTap != null) {
      widget.onCreateAccountTap!();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SignUpPage(
          authProvider: _authProvider,
          onRegistered: () => Navigator.of(routeContext).pop(),
          onSignInTap: () {
            Navigator.of(routeContext).pushReplacement(
              MaterialPageRoute<void>(
                builder: (signInContext) => SignInPage(
                  authProvider: _authProvider,
                  onSignedIn: () => Navigator.of(signInContext).pop(),
                  onSignUpTap: () => Navigator.of(signInContext).pop(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openSignInFlow() {
    if (widget.onSignInTap != null) {
      widget.onSignInTap!();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SignInPage(
          authProvider: _authProvider,
          onSignedIn: () => Navigator.of(routeContext).pop(),
          onSignUpTap: () {
            Navigator.of(routeContext).pushReplacement(
              MaterialPageRoute<void>(
                builder: (signUpContext) => SignUpPage(
                  authProvider: _authProvider,
                  onRegistered: () => Navigator.of(signUpContext).pop(),
                  onSignInTap: () => Navigator.of(signUpContext).pop(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openEditProfile() async {
    final saved = await EditProfileModal.show(
      context,
      authProvider: _authProvider,
      profileRepository: widget.profileRepository,
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('profile.profileUpdatedSuccess'.tr())),
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogTheme = Theme.of(dialogContext);
        final dialogTextColor = dialogTheme.colorScheme.onSurface;
        return AlertDialog(
          title: Text(
            'profile.signOutConfirmTitle'.tr(),
            style: dialogTheme.textTheme.titleLarge?.copyWith(
              color: dialogTextColor,
            ),
          ),
          content: Text(
            'profile.signOutConfirmBody'.tr(),
            style: dialogTheme.textTheme.bodyMedium?.copyWith(
              color: dialogTextColor,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('common.cancel'.tr()),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('profile.signOut'.tr()),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await _authProvider.signOut();
    }
  }

  void _showInfoDialog({required String titleKey, required String bodyKey}) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final dialogTheme = Theme.of(dialogContext);
        final dialogTextColor = dialogTheme.colorScheme.onSurface;
        return AlertDialog(
          title: Text(
            titleKey.tr(),
            style: dialogTheme.textTheme.titleLarge?.copyWith(
              color: dialogTextColor,
            ),
          ),
          content: Text(
            bodyKey.tr(),
            style: dialogTheme.textTheme.bodyMedium?.copyWith(
              color: dialogTextColor,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('common.ok'.tr()),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentLocaleCode = context.locale.languageCode;
    final themeProvider = context.watch<ThemeProvider>();
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.7);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          AfrahScreenHeader(
            title: 'profile.title'.tr(),
            onBack: widget.onBack,
            showBackButton:
                widget.showBackButton &&
                (widget.onBack != null || Navigator.of(context).canPop()),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: ListenableBuilder(
                listenable: _authProvider,
                builder: (context, _) {
                  final user = _authProvider.currentUser;
                  final isLoggedIn = user != null;

                  return SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.xl,
                    ),
                    child: Column(
                      children: [
                        if (isLoggedIn) ...[
                          AfrahAvatar(
                            size: AppSizes.avatarProfile,
                            showRing: true,
                            avatarUrl: user.avatarUrl,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            user.fullName,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge
                                ?.merge(AppTextStyles.screenTitle)
                                .copyWith(color: colorScheme.primary),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            user.email,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall
                                ?.merge(AppTextStyles.caption)
                                .copyWith(color: mutedColor),
                          ),
                        ] else ...[
                          const AfrahAvatar(
                            size: AppSizes.avatarProfile,
                            showRing: false,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'profile.guestInvitation'.tr(),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium
                                ?.merge(AppTextStyles.body)
                                .copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Column(
                              children: [
                                AfrahPrimaryButton(
                                  label: 'profile.createAccountButton'.tr(),
                                  onPressed: _openSignUpFlow,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                SizedBox(
                                  width: double.infinity,
                                  height: AppSizes.buttonHeight,
                                  child: OutlinedButton(
                                    onPressed: _openSignInFlow,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: colorScheme.secondary,
                                      side: BorderSide(
                                        color: colorScheme.secondary,
                                        width: AppSizes.borderThin,
                                      ),
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: AppRadius.button,
                                      ),
                                    ),
                                    child: Text(
                                      'auth.signInButton'.tr(),
                                      style: theme.textTheme.labelLarge
                                          ?.merge(AppTextStyles.button)
                                          .copyWith(
                                            color: colorScheme.secondary,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        ProfileMenuGroup(
                          children: [
                            if (isLoggedIn) ...[
                              ProfileMenuRow(
                                icon: Icons.storefront_outlined,
                                label: 'profile.myListings'.tr(),
                                onTap: widget.onOpenMyListings ?? () {},
                              ),
                              ProfileMenuRow(
                                icon: Icons.badge_outlined,
                                label: 'profile.personalInformation'.tr(),
                                onTap: _openEditProfile,
                              ),
                            ],
                            ProfileMenuRow(
                              icon: Icons.favorite_border_rounded,
                              label: 'profile.myFavorites'.tr(),
                              onTap: widget.onGoToFavourites ?? () {},
                            ),
                            ListTile(
                              leading: Icon(
                                themeProvider.isDarkMode
                                    ? Icons.dark_mode_rounded
                                    : Icons.light_mode_rounded,
                                color: colorScheme.secondary,
                              ),
                              title: Text('profile.theme'.tr()),
                              subtitle: Text(
                                themeProvider.isDarkMode
                                    ? 'profile.darkTheme'.tr()
                                    : 'profile.lightTheme'.tr(),
                              ),
                              trailing: IconButton(
                                tooltip: themeProvider.isDarkMode
                                    ? 'profile.lightTheme'.tr()
                                    : 'profile.darkTheme'.tr(),
                                onPressed: () => themeProvider.toggleTheme(),
                                icon: Icon(
                                  themeProvider.isDarkMode
                                      ? Icons.light_mode
                                      : Icons.dark_mode,
                                  color: colorScheme.primary,
                                ),
                              ),
                              contentPadding: const EdgeInsetsDirectional.only(
                                start: AppSpacing.lg,
                                end: AppSpacing.md,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ProfileMenuRow(
                                  icon: Icons.language_rounded,
                                  label: 'profile.language'.tr(),
                                  trailingText: _currentLanguageLabel(
                                    currentLocaleCode,
                                  ),
                                  trailingIcon: _isLanguageExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  onTap: () {
                                    setState(() {
                                      _isLanguageExpanded =
                                          !_isLanguageExpanded;
                                    });
                                  },
                                ),
                                AnimatedCrossFade(
                                  duration: AppDurations.fast,
                                  crossFadeState: _isLanguageExpanded
                                      ? CrossFadeState.showSecond
                                      : CrossFadeState.showFirst,
                                  firstChild: const SizedBox(
                                    width: double.infinity,
                                  ),
                                  secondChild: _LanguageOptionsPanel(
                                    currentLanguageCode: currentLocaleCode,
                                    onSelectArabic: () {
                                      context.setLocale(const Locale('ar'));
                                      setState(
                                        () => _isLanguageExpanded = false,
                                      );
                                    },
                                    onSelectFrench: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'profile.frenchComingSoon'.tr(),
                                          ),
                                        ),
                                      );
                                    },
                                    onSelectEnglish: () {
                                      context.setLocale(const Locale('en'));
                                      setState(
                                        () => _isLanguageExpanded = false,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ProfileMenuGroup(
                          children: [
                            ProfileMenuRow(
                              icon: Icons.help_outline_rounded,
                              label: 'profile.help'.tr(),
                              onTap: () => _showInfoDialog(
                                titleKey: 'profile.helpDialogTitle',
                                bodyKey: 'profile.helpDialogBody',
                              ),
                            ),
                            ProfileMenuRow(
                              icon: Icons.phone_outlined,
                              label: 'profile.contactUs'.tr(),
                              onTap: () => _showInfoDialog(
                                titleKey: 'profile.contactDialogTitle',
                                bodyKey: 'profile.contactDialogBody',
                              ),
                            ),
                            ProfileMenuRow(
                              icon: Icons.info_outline_rounded,
                              label: 'profile.aboutUs'.tr(),
                              onTap: () => _showInfoDialog(
                                titleKey: 'profile.aboutDialogTitle',
                                bodyKey: 'profile.aboutDialogBody',
                              ),
                            ),
                            ProfileMenuRow(
                              icon: Icons.description_outlined,
                              label: 'profile.privacyPolicyTerms'.tr(),
                              onTap: () => _showInfoDialog(
                                titleKey: 'profile.privacyDialogTitle',
                                bodyKey: 'profile.privacyDialogBody',
                              ),
                            ),
                          ],
                        ),
                        if (isLoggedIn) ...[
                          const SizedBox(height: AppSpacing.xl),
                          ProfileMenuGroup(
                            children: [
                              ProfileMenuRow(
                                icon: Icons.logout_rounded,
                                label: 'profile.signOut'.tr(),
                                isDestructive: true,
                                onTap: _confirmSignOut,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOptionsPanel extends StatelessWidget {
  const _LanguageOptionsPanel({
    required this.currentLanguageCode,
    required this.onSelectArabic,
    required this.onSelectFrench,
    required this.onSelectEnglish,
  });

  final String currentLanguageCode;
  final VoidCallback onSelectArabic;
  final VoidCallback onSelectFrench;
  final VoidCallback onSelectEnglish;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(
          height: AppSizes.borderThin,
          thickness: AppSizes.borderThin,
          color: colorScheme.outline,
        ),
        _LanguageOptionRow(
          flagAsset: 'assets/images/flag_ar.png',
          label: 'profile.langArabic'.tr(),
          isSelected: currentLanguageCode == 'ar',
          onTap: onSelectArabic,
        ),
        _LanguageOptionRow(
          flagAsset: 'assets/images/flag_fr.png',
          label: 'profile.langFrench'.tr(),
          isSelected: currentLanguageCode == 'fr',
          trailingBadge: 'common.comingSoon'.tr(),
          onTap: onSelectFrench,
        ),
        _LanguageOptionRow(
          flagAsset: 'assets/images/flag_en.png',
          label: 'profile.langEnglish'.tr(),
          isSelected: currentLanguageCode == 'en',
          onTap: onSelectEnglish,
        ),
      ],
    );
  }
}

class _LanguageOptionRow extends StatelessWidget {
  const _LanguageOptionRow({
    required this.flagAsset,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.trailingBadge,
  });

  final String flagAsset;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String? trailingBadge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.55);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSizes.buttonHeight - AppSpacing.xs,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xxl + AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  flagAsset,
                  width: AppSizes.iconMd,
                  height: AppSizes.iconMd,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium
                      ?.merge(AppTextStyles.body)
                      .copyWith(
                        color: isSelected
                            ? colorScheme.secondary
                            : colorScheme.onSurface.withValues(alpha: 0.85),
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                ),
              ),
              if (trailingBadge != null)
                Text(
                  trailingBadge!,
                  style: theme.textTheme.labelSmall
                      ?.merge(AppTextStyles.caption)
                      .copyWith(color: mutedColor),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
