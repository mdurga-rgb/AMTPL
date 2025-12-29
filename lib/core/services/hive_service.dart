import 'package:hive_flutter/hive_flutter.dart';
import '../../models/user_model.dart';
class HiveService {
  static const String _userBoxName = 'user_box';
  static Box<UserModel>? _userBox;
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(UserModelAdapter());
    _userBox = await Hive.openBox<UserModel>(_userBoxName);
  }
  static Box<UserModel> get userBox {
    if (_userBox == null) {
      throw Exception('HiveService not initialized. Call init() first.');
    }
    return _userBox!;
  }
  static Future<void> saveUser(UserModel user) async {
    try {
      await userBox.put('current_user', user);
    } catch (e) {
      rethrow;
    }
  }
  static UserModel? getUser() {
    try {
      return userBox.get('current_user');
    } catch (e) {
      return null;
    }
  }
  static bool hasUser() {
    try {
      return userBox.containsKey('current_user');
    } catch (e) {
      return false;
    }
  }
  static Future<void> deleteUser() async {
    try {
      await userBox.delete('current_user');
    } catch (e) {
      rethrow;
    }
  }
  static Future<void> updateUser(UserModel user) async {
    try {
      await userBox.put('current_user', user);
    } catch (e) {
      rethrow;
    }
  }
  static Future<void> clearAll() async {
    try {
      await userBox.clear();
    } catch (e) {
      rethrow;
    }
  }
  static Future<void> close() async {
    try {
      await userBox.close();
    } catch (e) {
    }
  }
}