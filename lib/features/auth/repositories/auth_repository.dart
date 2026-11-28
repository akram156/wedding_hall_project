import 'package:wedding_hall_project/features/auth/models/user_model.dart';

/// Exception thrown by [AuthRepository] with a localization key in [messageKey].
class AuthException implements Exception {
  const AuthException(this.messageKey);

  final String messageKey;

  @override
  String toString() => 'AuthException($messageKey)';
}

/// Contract for authentication operations.
///
/// Swap [MockAuthRepository] for a Firebase implementation without changing UI.
abstract class AuthRepository {
  /// Returns the currently signed-in user synchronously if cached, or `null` for guest.
  UserModel? get currentUser;

  /// Emits auth state changes whenever the signed-in user signs in, updates, or signs out.
  Stream<UserModel?> get authStateChanges;

  /// Fetches the current authenticated user asynchronously.
  Future<UserModel?> getCurrentUser();

  /// Signs in an existing provider/user with [email] and [password].
  Future<UserModel> signIn({required String email, required String password});

  /// Registers a new service provider account.
  Future<UserModel> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  });

  /// Signs out the current user and returns the app to guest state.
  Future<void> signOut();

  /// Syncs an updated [user] object into the active auth cache.
  void syncUser(UserModel user);
}
