import 'package:wedding_hall_project/features/auth/models/user_model.dart';
import 'package:wedding_hall_project/features/profile/repositories/profile_repository.dart';

/// In-memory mock implementation of [ProfileRepository].
class MockProfileRepository implements ProfileRepository {
  @override
  Future<UserModel> updateProfile({
    required UserModel currentUser,
    required String fullName,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final parts = fullName.trim().split(RegExp(r'\s+'));
    final firstName = parts.isNotEmpty ? parts.first : currentUser.firstName;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    return currentUser.copyWith(
      firstName: firstName,
      lastName: lastName,
      email: email.trim().toLowerCase(),
      phone: phone.replaceAll(RegExp(r'\s+'), ''),
      avatarUrl: avatarUrl ?? currentUser.avatarUrl,
    );
  }
}
