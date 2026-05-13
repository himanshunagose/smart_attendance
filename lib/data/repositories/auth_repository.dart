import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_attendance/core/constants/app_constants.dart';
import 'package:smart_attendance/data/models/user_model.dart';

class AuthRepository {
  final Box<UserModel> _userBox = Hive.box<UserModel>(AppConstants.userBox);

  Future<UserModel?> login(String email, String password) async {
    try {
      final users = _userBox.values.toList();
      final user = users.firstWhere(
        (u) => u.email == email && u.password == password,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.keyIsLoggedIn, true);
      await prefs.setString(AppConstants.keyUserId, user.id);
      await prefs.setString(AppConstants.keyUserRole, user.role);

      return user;
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(AppConstants.keyUserId);
    if (userId == null) return null;

    try {
      return _userBox.values.firstWhere((u) => u.id == userId);
    } catch (e) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  List<UserModel> getAllUsers() {
    return _userBox.values.toList();
  }
}
