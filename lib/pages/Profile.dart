import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:wedding_hall_project/core/theme/theme_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final isArabic = context.locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "THIS IS THE PROFILE PAGE",
              style: AppTextStyles.screenTitle.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            // Theme Toggle
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  color: theme.colorScheme.primary,
                  size: AppSizes.iconMd,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  themeProvider.isDarkMode ? "Dark Theme" : "Light Theme",
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (value) {
                    themeProvider.toggleTheme(value);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            // Language Switcher Test
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.language,
                  color: theme.colorScheme.primary,
                  size: AppSizes.iconMd,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  isArabic ? "العربية" : "English",
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                OutlinedButton(
                  onPressed: () {
                    final nextLocale =
                        isArabic ? const Locale('en') : const Locale('ar');
                    context.setLocale(nextLocale);
                  },
                  child: Text(isArabic ? "Switch to English" : "تغيير للعربية"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}