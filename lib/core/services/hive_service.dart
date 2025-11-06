import 'package:hive_flutter/hive_flutter.dart';
import '../../models/user_model.dart';

class HiveService {
  static const String _userBoxName = 'user_box';
  static Box<UserModel>? _userBox;

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(UserModelAdapter());

    // Open boxes
    _userBox = await Hive.openBox<UserModel>(_userBoxName);
  }

  // Get user box
  static Box<UserModel> get userBox {
    if (_userBox == null) {
      throw Exception('HiveService not initialized. Call init() first.');
    }
    return _userBox!;
  }

  // Save user data
  static Future<void> saveUser(UserModel user) async {
    try {
      await userBox.put('current_user', user);
      print('🔍 [HIVE] User saved successfully: ${user.toString()}');
    } catch (e) {
      print('🔍 [HIVE] Error saving user: $e');
      rethrow;
    }
  }

  // Get current user
  static UserModel? getUser() {
    try {
      final user = userBox.get('current_user');
      if (user != null) {
        print('🔍 [HIVE] User retrieved: ${user.toString()}');
      } else {
        print('🔍 [HIVE] No user found in storage');
      }
      return user;
    } catch (e) {
      print('🔍 [HIVE] Error getting user: $e');
      return null;
    }
  }

  // Check if user exists
  static bool hasUser() {
    try {
      return userBox.containsKey('current_user');
    } catch (e) {
      print('🔍 [HIVE] Error checking user existence: $e');
      return false;
    }
  }

  // Delete user data
  static Future<void> deleteUser() async {
    try {
      await userBox.delete('current_user');
      print('🔍 [HIVE] User data deleted successfully');
    } catch (e) {
      print('🔍 [HIVE] Error deleting user: $e');
      rethrow;
    }
  }

  // Update user data
  static Future<void> updateUser(UserModel user) async {
    try {
      await userBox.put('current_user', user);
      print('🔍 [HIVE] User updated successfully: ${user.toString()}');
    } catch (e) {
      print('🔍 [HIVE] Error updating user: $e');
      rethrow;
    }
  }

  // Clear all data
  static Future<void> clearAll() async {
    try {
      await userBox.clear();
      print('🔍 [HIVE] All user data cleared');
    } catch (e) {
      print('🔍 [HIVE] Error clearing all data: $e');
      rethrow;
    }
  }

  // Close boxes (call this when app is disposed)
  static Future<void> close() async {
    try {
      await userBox.close();
      print('🔍 [HIVE] User box closed');
    } catch (e) {
      print('🔍 [HIVE] Error closing box: $e');
    }
  }
}
