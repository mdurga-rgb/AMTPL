import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/admin_user_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class AdminAuthRepository {
  FirebaseAuth get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (e) {
      throw Exception(
        'Firebase Auth is not initialized. Please ensure Firebase.initializeApp() has been called before using AdminAuthRepository.',
      );
    }
  }
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called before using AdminAuthRepository.',
      );
    }
  }
  static const String _adminUsersCollection = 'admin_users';
  User? get currentFirebaseUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Future<AdminAuthResult> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      if (email.trim().isEmpty) {
        return AdminAuthResult.error('Email is required.'.tr());
      }
      if (password.isEmpty) {
        return AdminAuthResult.error('Password is required.'.tr());
      }
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = userCredential.user;
      if (user == null) {
        return AdminAuthResult.error('Sign-in failed: No user returned.');
      }
      final adminUserDoc = await _firestore
          .collection(_adminUsersCollection)
          .doc(user.uid)
          .get();
      if (!adminUserDoc.exists) {
        await _createAdminUserDocument(user);
      } else {
        await _updateLastLogin(user.uid);
      }
      final adminUser = await getAdminUser(user.uid);
      if (adminUser == null) {
        return AdminAuthResult.error('Failed to load admin user data.');
      }
      if (!adminUser.isActive) {
        await _auth.signOut();
        return AdminAuthResult.error(
          'Your admin account has been deactivated. Please contact support.',
        );
      }
      return AdminAuthResult.success(adminUser);
    } on FirebaseAuthException catch (e) {
      return AdminAuthResult.error(_getAuthErrorMessage(e));
    } catch (e) {
      return AdminAuthResult.error('An unexpected error occurred: $e');
    }
  }
  Future<AdminAuthResult> signUpWithEmailAndPassword(
    String email,
    String password, {
    String? displayName,
  }) async {
    try {
      if (email.trim().isEmpty) {
        return AdminAuthResult.error('Email is required.'.tr());
      }
      if (password.isEmpty) {
        return AdminAuthResult.error('Password is required.'.tr());
      }
      if (password.length < 6) {
        return AdminAuthResult.error(
          'Password must be at least 6 characters long.',
        );
      }
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = userCredential.user;
      if (user == null) {
        return AdminAuthResult.error('Sign-up failed: No user returned.');
      }
      if (displayName != null && displayName.isNotEmpty) {
        await user.updateDisplayName(displayName);
        await user.reload();
      }
      await _createAdminUserDocument(user, displayName: displayName);
      final adminUser = await getAdminUser(user.uid);
      if (adminUser == null) {
        return AdminAuthResult.error('Failed to load admin user data.');
      }
      return AdminAuthResult.success(adminUser);
    } on FirebaseAuthException catch (e) {
      return AdminAuthResult.error(_getAuthErrorMessage(e));
    } catch (e) {
      return AdminAuthResult.error('An unexpected error occurred: $e');
    }
  }
  Future<void> signOut() async {
    await _auth.signOut();
  }
  Future<AdminUser?> getAdminUser(String uid) async {
    try {
      final doc = await _firestore
          .collection(_adminUsersCollection)
          .doc(uid)
          .get();
      if (doc.exists) {
        return AdminUser.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      AppLogger.d('Error getting admin user: $e');
      return null;
    }
  }
  Future<AdminUser?> getCurrentAdminUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return getAdminUser(user.uid);
  }
  Future<void> _createAdminUserDocument(
    User user, {
    String? displayName,
  }) async {
    try {
      final adminUser = AdminUser.fromFirebaseAuthUser(
        user.uid,
        user.email ?? '',
        displayName: displayName ?? user.displayName,
        photoUrl: user.photoURL,
      );
      await _firestore
          .collection(_adminUsersCollection)
          .doc(user.uid)
          .set(adminUser.toFirestore());
    } catch (e) {
      AppLogger.d('Error creating admin user document: $e');
      rethrow;
    }
  }
  Future<void> _updateLastLogin(String uid) async {
    try {
      await _firestore.collection(_adminUsersCollection).doc(uid).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      AppLogger.d('Error updating last login: $e');
    }
  }
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No admin account found with this email.'.tr();
      case 'wrong-password':
        return 'Incorrect password.'.tr();
      case 'invalid-email':
        return 'Invalid email address.'.tr();
      case 'user-disabled':
        return 'This admin account has been disabled.'.tr();
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.'.tr();
      case 'operation-not-allowed':
        return 'Email/password authentication is not enabled. Please contact the administrator.';
      case 'weak-password':
        return 'Password is too weak. Please use a stronger password (at least 6 characters).'.tr();
      case 'email-already-in-use':
        return 'An account already exists with this email. Please sign in instead.'.tr();
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.'.tr();
      default:
        return 'Authentication failed: ${e.message ?? e.code}';
    }
  }
  Future<bool> updateAdminProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (displayName != null) updateData['displayName'] = displayName;
      if (photoUrl != null) updateData['photoUrl'] = photoUrl;
      if (metadata != null) updateData['metadata'] = metadata;
      await _firestore
          .collection(_adminUsersCollection)
          .doc(uid)
          .update(updateData);
      return true;
    } catch (e) {
      AppLogger.d('Error updating admin profile: $e');
      return false;
    }
  }
  Future<bool> isEmailRegistered(String email) async {
    try {
      final query = await _firestore
          .collection(_adminUsersCollection)
          .where('email'.tr(), isEqualTo: email.trim())
          .limit(1)
          .get();
      return query.docs.isNotEmpty;
    } catch (e) {
      AppLogger.d('Error checking email: $e');
      return false;
    }
  }
}
class AdminAuthResult {
  final bool success;
  final AdminUser? adminUser;
  final String? error;
  AdminAuthResult.success(this.adminUser)
      : success = true,
        error = null;
  AdminAuthResult.error(this.error)
      : success = false,
        adminUser = null;
}