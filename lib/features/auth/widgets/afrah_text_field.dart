import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

/// Shared rounded input field matching Figma's auth and profile forms.
///
/// Supports optional password obscure toggle when [isPassword] is `true`.
class AfrahTextField extends StatefulWidget {
  const AfrahTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.isPassword = false,
    this.onFieldSubmitted,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool isPassword;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;

  @override
  State<AfrahTextField> createState() => _AfrahTextFieldState();
}

class _AfrahTextFieldState extends State<AfrahTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedColor = colorScheme.onSurface.withValues(alpha: 0.55);

    final border = OutlineInputBorder(
      borderRadius: AppRadius.field,
      borderSide: BorderSide(
        color: colorScheme.outline,
        width: AppSizes.borderThin,
      ),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: AppRadius.field,
      borderSide: BorderSide(
        color: colorScheme.secondary,
        width: AppSizes.borderThin,
      ),
    );

    final errorBorder = OutlineInputBorder(
      borderRadius: AppRadius.field,
      borderSide: BorderSide(
        color: colorScheme.error,
        width: AppSizes.borderThin,
      ),
    );

    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: widget.isPassword ? _obscured : false,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      validator: widget.validator,
      onFieldSubmitted: widget.onFieldSubmitted,
      style: theme.textTheme.bodyMedium
          ?.merge(AppTextStyles.body)
          .copyWith(color: colorScheme.onSurface),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: theme.textTheme.bodyMedium
            ?.merge(AppTextStyles.body)
            .copyWith(color: mutedColor),
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: AppSpacing.fieldInsets,
        constraints: const BoxConstraints(minHeight: AppSizes.fieldHeight),
        prefixIcon: Icon(
          widget.prefixIcon,
          color: mutedColor,
          size: AppSizes.iconMd,
        ),
        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () => setState(() => _obscured = !_obscured),
                tooltip: 'auth.togglePasswordTooltip'.tr(),
                icon: Icon(
                  _obscured
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: mutedColor,
                  size: AppSizes.iconMd,
                ),
              )
            : null,
        border: border,
        enabledBorder: border,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
      ),
    );
  }
}
