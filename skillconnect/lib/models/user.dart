// SkillConnect — User Model

class User {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String? address;
  final String preferredLanguage;
  final String? profileImageUrl;
  final String createdAt;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.address,
    this.preferredLanguage = 'en',
    this.profileImageUrl,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      fullName: json['full_name'],
      email: json['email'],
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? 'customer',
      address: json['address'],
      preferredLanguage: json['preferred_language'] ?? 'en',
      profileImageUrl: json['profile_image_url'],
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'address': address,
      'preferred_language': preferredLanguage,
    };
  }
}
