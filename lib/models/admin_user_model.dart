class AdminUserModel {
  final String id;
  final String username;
  final String email;
  final String role;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final bool isActive;
  final String? profileImage;

  AdminUserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.createdAt,
    this.lastLogin,
    this.isActive = true,
    this.profileImage,
  });

  // Helper method to get display name
  String get displayName => username;

  // Helper method to get initials for avatar
  String get initials {
    final words = username.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return username[0].toUpperCase();
  }

  // Copy with method for updates
  AdminUserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? role,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isActive,
    String? profileImage,
  }) {
    return AdminUserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
      profileImage: profileImage ?? this.profileImage,
    );
  }

  @override
  String toString() {
    return 'AdminUserModel(id: $id, username: $username, email: $email, role: $role, isActive: $isActive)';
  }
}
