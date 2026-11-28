import 'package:easy_localization/easy_localization.dart';

/// Shared localized form validators for Sign In, Sign Up, and Edit Profile.
class AuthValidators {
  AuthValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  // Algerian mobile numbers: 05, 06, or 07 followed by 8 digits (10 digits total).
  static final RegExp _algerianPhoneRegex = RegExp(r'^0[567]\d{8}$');

  /// Validates that [value] is non-empty after trimming.
  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'auth.errors.requiredField'.tr();
    }
    return null;
  }

  /// Validates a standard email format.
  static String? email(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'auth.errors.invalidEmail'.tr();
    }
    return null;
  }

  /// Validates an Algerian mobile phone number (`05`/`06`/`07` + 8 digits).
  static String? algerianPhone(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    final cleaned = value!.replaceAll(RegExp(r'[\s-]'), '');
    if (!_algerianPhoneRegex.hasMatch(cleaned)) {
      return 'auth.errors.invalidPhone'.tr();
    }
    return null;
  }

  /// Validates password presence and minimum length (6 characters).
  static String? password(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value!.length < 6) {
      return 'auth.errors.passwordTooShort'.tr();
    }
    return null;
  }

  /// Validates that [value] matches [originalPassword].
  static String? confirmPassword(String? value, String originalPassword) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value != originalPassword) {
      return 'auth.errors.passwordsDoNotMatch'.tr();
    }
    return null;
  }
}
