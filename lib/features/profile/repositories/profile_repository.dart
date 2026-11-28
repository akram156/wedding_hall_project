import 'package:wedding_hall_project/features/auth/models/user_model.dart';

/// Exception thrown by [ProfileRepository] with a localization key in [messageKey].
class ProfileException implements Exception {
  const ProfileException(this.messageKey);

  final String messageKey;

  @override
  String toString() => 'ProfileException($messageKey)';
}

/// Contract for updating and reading profile fields.
abstract class ProfileRepository {
  /// Persists updated profile fields for [currentUser] and returns the updated model.
  Future<UserModel> updateProfile({
    required UserModel currentUser,
    required String fullName,
    required String email,
    required String phone,
    String? avatarUrl,
  });
}
