import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_model.dart';

class AuthState with ChangeNotifier {
  late Box _userBox;
  late Box _authBox;

  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // Initialize Hive
  static Future<void> initHive({bool reset = false}) async {
    if (reset) {
      await Hive.deleteBoxFromDisk('users');
      await Hive.deleteBoxFromDisk('auth');
    }
    await Hive.openBox('users');
    await Hive.openBox('auth');
  }

  // Initialize boxes in constructor
  AuthState() {
    _initBoxes();
  }

  Future<void> _initBoxes() async {
    _userBox = Hive.box('users');
    _authBox = Hive.box('auth');
  }

  // Login method
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 2));

    if (!_userBox.isOpen || !_authBox.isOpen) {
      await _initBoxes();
    }

    for (var key in _userBox.keys) {
      final userMap = _userBox.get(key);
      if (userMap is Map) {
        final user = User.fromMap(Map<String, dynamic>.from(userMap));

        if (user.email == email && user.password == password) {
          _currentUser = user;
          await _authBox.put('currentUser', user.toMap());
          notifyListeners();
          return true;
        }
      }
    }
    return false;
  }

  // Signup method - HAPUS PARAMETER DEFAULT PASSWORD
  Future<bool> signup(User newUser) async {
    await Future.delayed(const Duration(seconds: 2));

    if (!_userBox.isOpen) {
      await _initBoxes();
    }

    // HAPUS VALIDASI DEFAULT PASSWORD DI SINI

    // Check if email already exists
    for (var key in _userBox.keys) {
      final userMap = _userBox.get(key);
      if (userMap is Map) {
        final user = User.fromMap(Map<String, dynamic>.from(userMap));
        if (user.email == newUser.email) {
          return false;
        }
      }
    }

    await _userBox.put(newUser.id, newUser.toMap());
    return true;
  }

  // Logout method
  Future<void> logout() async {
    _currentUser = null;
    await _authBox.delete('currentUser');
    notifyListeners();
  }

  // Check if user is logged in from storage
  Future<void> checkLoginStatus() async {
    if (!_authBox.isOpen) {
      await _initBoxes();
    }

    final userMap = _authBox.get('currentUser');
    if (userMap != null && userMap is Map) {
      _currentUser = User.fromMap(Map<String, dynamic>.from(userMap));
      notifyListeners();
    }
  }

  Future<void> updateCurrentUser(User updatedUser) async {
    _currentUser = updatedUser;
    await _authBox.put('currentUser', updatedUser.toMap());
    notifyListeners();
  }
}