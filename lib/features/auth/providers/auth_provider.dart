import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wedding_hall_project/features/auth/models/user_model.dart';
import 'package:wedding_hall_project/features/auth/repositories/auth_repository.dart';
import 'package:wedding_hall_project/features/auth/repositories/mock_auth_repository.dart';
import 'package:wedding_hall_project/features/profile/repositories/mock_profile_repository.dart';
import 'package:wedding_hall_project/features/profile/repositories/profile_repository.dart';

/// Shared authentication & profile state controller using [ChangeNotifier] (`provider`).
///
/// UI depends only on [AuthRepository] and [ProfileRepository] abstractions.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthRepository? authRepository,
    ProfileRepository? profileRepository,
  }) : _authRepository = authRepository ?? MockAuthRepository(),
       _profileRepository = profileRepository ?? MockProfileRepository() {
    _currentUser = _authRepository.currentUser;
    _subscription = _authRepository.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  StreamSubscription<UserModel?>? _subscription;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorKey;

  /// Currently signed-in user, or `null` when browsing as guest.
  UserModel? get currentUser => _currentUser;

  /// Whether a user session is active.
  bool get isLoggedIn => _currentUser != null;

  /// Whether the signed-in user has provider privileges.
  bool get isProvider => _currentUser?.isProvider ?? false;

  /// True while an auth or profile request is in progress.
  bool get isLoading => _isLoading;

  /// Localization key for the latest auth/profile error, if any.
  String? get errorKey => _errorKey;

  /// Exposes the underlying [AuthRepository] interface.
  AuthRepository get authRepository => _authRepository;

  /// Exposes the underlying [ProfileRepository] interface.
  ProfileRepository get profileRepository => _profileRepository;

  /// Clears any displayed auth error message.
  void clearError() {
    if (_errorKey != null) {
      _errorKey = null;
      notifyListeners();
    }
  }

  /// Attempts to sign in with [email] and [password]. Returns `true` on success.
  Future<bool> signIn({required String email, required String password}) async {
    _setLoading(true);
    _errorKey = null;
    try {
      _currentUser = await _authRepository.signIn(
        email: email,
        password: password,
      );
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorKey = e.messageKey;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorKey = 'auth.errors.generic';
      _setLoading(false);
      return false;
    }
  }

  /// Registers a new provider account. Returns `true` on success.
  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    _errorKey = null;
    try {
      _currentUser = await _authRepository.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
      );
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorKey = e.messageKey;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorKey = 'auth.errors.generic';
      _setLoading(false);
      return false;
    }
  }

  /// Updates the current user's profile fields via [ProfileRepository].
  Future<bool> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    final user = _currentUser;
    if (user == null) {
      _errorKey = 'auth.errors.generic';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorKey = null;
    try {
      final updated = await _profileRepository.updateProfile(
        currentUser: user,
        fullName: fullName,
        email: email,
        phone: phone,
        avatarUrl: avatarUrl,
      );
      _currentUser = updated;
      _authRepository.syncUser(updated);
      _setLoading(false);
      return true;
    } on ProfileException catch (e) {
      _errorKey = e.messageKey;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorKey = 'auth.errors.generic';
      _setLoading(false);
      return false;
    }
  }

  /// Signs out the current user and returns to guest state.
  Future<void> signOut() async {
    _setLoading(true);
    _errorKey = null;
    try {
      await _authRepository.signOut();
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
