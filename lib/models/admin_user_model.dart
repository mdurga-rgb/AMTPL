import 'package:cloud_firestore/cloud_firestore.dart';
class AdminUser {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool isActive;
  final String role;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final Map<String, dynamic>? metadata;
  AdminUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.isActive = true,
    this.role = 'admin',
    required this.createdAt,
    this.lastLoginAt,
    this.metadata,
  });
  factory AdminUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdminUser(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      photoUrl: data['photoUrl'],
      isActive: data['isActive'] ?? true,
      role: data['role'] ?? 'admin',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }
  factory AdminUser.fromFirebaseAuthUser(
    String uid,
    String email, {
    String? displayName,
    String? photoUrl,
  }) {
    return AdminUser(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      isActive: true,
      role: 'admin',
      createdAt: DateTime.now(),
    );
  }
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': lastLoginAt != null
          ? Timestamp.fromDate(lastLoginAt!)
          : null,
      'metadata': metadata,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
  AdminUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    bool? isActive,
    String? role,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? metadata,
  }) {
    return AdminUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      metadata: metadata ?? this.metadata,
    );
  }
  bool get isSuperAdmin => role == 'super_admin';
  String get displayNameOrEmail => displayName ?? email;
  @override
  String toString() {
    return 'AdminUser(uid: $uid, email: $email, role: $role, isActive: $isActive)';
  }
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdminUser && other.uid == uid;
  }
  @override
  int get hashCode => uid.hashCode;
}