import 'dart:async';

import 'package:wedding_hall_project/features/auth/models/user_model.dart';
import 'package:wedding_hall_project/features/auth/repositories/auth_repository.dart';

/// In-memory mock implementation of [AuthRepository] for MVP development.
///
/// Supports Guest (`null`) and Logged-in Provider states:
/// - Sign In with `fail@afrah.dz` simulates an invalid-credentials failure.
/// - Sign In with any other valid-format email/password succeeds.
/// - Sign Up with `taken@afrah.dz` simulates email-already-in-use failure.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({UserModel? initialUser}) : _currentUser = initialUser;

  /// Email reserved to simulate failed Sign In in QA/previews.
  static const String failingSignInEmail = 'fail@afrah.dz';

  /// Email reserved to simulate duplicate-account failure during Sign Up.
  static const String takenSignUpEmail = 'taken@afrah.dz';

  /// Default demo provider account matching the Figma profile design.
  static const UserModel demoProvider = UserModel(
    id: 'provider_001',
    firstName: 'Soumaya',
    lastName: 'Benali',
    email: 'soumaya_benali@gmail.com',
    phone: '0554616592',
    isProvider: true,
  );

  final StreamController<UserModel?> _controller =
      StreamController<UserModel?>.broadcast();
  UserModel? _currentUser;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  Stream<UserModel?> get authStateChanges => _controller.stream;

  @override
  Future<UserModel?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final normalized = email.trim().toLowerCase();
    if (normalized == failingSignInEmail || password.trim().length < 6) {
      throw const AuthException('auth.errors.invalidCredentials');
    }

    final user = normalized == demoProvider.email
        ? demoProvider
        : demoProvider.copyWith(email: normalized);
    _currentUser = user;
    _controller.add(_currentUser);
    return user;
  }

  @override
  Future<UserModel> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final normalized = email.trim().toLowerCase();
    if (normalized == takenSignUpEmail) {
      throw const AuthException('auth.errors.emailAlreadyInUse');
    }

    final user = UserModel(
      id: 'provider_${DateTime.now().millisecondsSinceEpoch}',
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: normalized,
      phone: phone.replaceAll(RegExp(r'\s+'), ''),
      isProvider: true,
    );
    _currentUser = user;
    _controller.add(_currentUser);
    return user;
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _currentUser = null;
    _controller.add(null);
  }

  @override
  void syncUser(UserModel user) {
    _currentUser = user;
    _controller.add(_currentUser);
  }

  /// Disposes internal stream resources when no longer needed.
  void dispose() {
    _controller.close();
  }
}
