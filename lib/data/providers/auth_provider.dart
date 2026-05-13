import 'package:flutter/material.dart';
import 'package:smart_attendance/data/models/user_model.dart';
import 'package:smart_attendance/data/repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authRepository.login(email, password);
    _user = result;

    _isLoading = false;
    notifyListeners();
    return result != null;
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> checkLoginStatus() async {
    _user = await _authRepository.getCurrentUser();
    notifyListeners();
  }
}
