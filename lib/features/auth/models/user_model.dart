/// Represents an authenticated Afrah user (client or service provider).
class UserModel {
  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.isProvider = true,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? avatarUrl;
  final bool isProvider;

  /// Combined display name derived from [firstName] and [lastName].
  String get fullName => '$firstName $lastName'.trim();

  /// Returns a copy of this user with updated fields.
  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? avatarUrl,
    bool? isProvider,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isProvider: isProvider ?? this.isProvider,
    );
  }

  /// Creates a [UserModel] from a serialized JSON/Firestore map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      isProvider: json['isProvider'] as bool? ?? true,
    );
  }

  /// Serializes this [UserModel] for persistence or remote storage.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'isProvider': isProvider,
    };
  }
}
