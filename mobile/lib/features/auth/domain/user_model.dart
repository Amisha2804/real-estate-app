class UserModel {
  final String id;
  final String role; // USER | AGENT | ADMIN
  final String fullName;
  final String? email;
  final String phone;
  final String? avatarUrl;
  final String? bio;
  final bool isPhoneVerified;

  const UserModel({
    required this.id,
    required this.role,
    required this.fullName,
    required this.phone,
    this.email,
    this.avatarUrl,
    this.bio,
    this.isPhoneVerified = false,
  });

  bool get isAgent => role == 'AGENT';
  bool get isAdmin => role == 'ADMIN';

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        role: (json['role'] ?? 'USER') as String,
        fullName: (json['fullName'] ?? 'User') as String,
        email: json['email'] as String?,
        phone: (json['phone'] ?? '') as String,
        avatarUrl: json['avatarUrl'] as String?,
        bio: json['bio'] as String?,
        isPhoneVerified: (json['isPhoneVerified'] ?? false) as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'avatarUrl': avatarUrl,
        'bio': bio,
        'isPhoneVerified': isPhoneVerified,
      };
}
