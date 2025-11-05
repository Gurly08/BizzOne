import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_model.dart';
import '../services/image_sv.dart';
import '../utils/helper.dart';

class UserManagementState with ChangeNotifier {
  late Box _userBox;

  List<User> _users = [];

  List<User> get users => _users;

  UserManagementState() {
    _initBox();
  }

  Future<void> _initBox() async {
    _userBox = Hive.box('users');
    _loadUsers();
  }

  void _loadUsers() {
    _users.clear();
    if (!_userBox.isOpen) return;

    for (var key in _userBox.keys) {
      final userMap = _userBox.get(key);
      if (userMap is Map) {
        final user = User.fromMap(Map<String, dynamic>.from(userMap));
        _users.add(user);
      }
    }
    _users.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    notifyListeners();
  }

  void printAllUsers() {
    print('=== ALL USERS IN HIVE ===');
    for (var key in _userBox.keys) {
      final userMap = _userBox.get(key);
      if (userMap is Map) {
        final user = User.fromMap(Map<String, dynamic>.from(userMap));
        print('ID: ${user.id}');
        print('Username: ${user.username}');
        print('Email: ${user.email}');
        print('Role: ${user.role}');
        print('---');
      }
    }
  }

  // Create new user
  Future<void> createUser(User user) async {
    if (!_userBox.isOpen) {
      await _initBox();
    }
    await _userBox.put(user.id, user.toMap());
    _loadUsers();
  }

  // Update user
  Future<void> updateUser(User user) async {
    if (!_userBox.isOpen) {
      await _initBox();
    }
    final updatedUser = user.copyWith(
      updatedAt: Helpers.formatDateTime(DateTime.now()),
    );
    await _userBox.put(user.id, updatedUser.toMap());
    _loadUsers();
  }

  // Update user profile image
  Future<void> updateUserProfileImage(String userId, String? imagePath) async {
    if (!_userBox.isOpen) {
      await _initBox();
    }

    final user = getUserById(userId);
    if (user != null) {
      // Hapus gambar lama jika ada
      if (user.profileImagePath != null && user.profileImagePath != imagePath) {
        await ImageService.deleteImage(user.profileImagePath);
      }

      final updatedUser = user.copyWith(
        profileImagePath: imagePath,
        updatedAt: Helpers.formatDateTime(DateTime.now()),
      );
      await _userBox.put(userId, updatedUser.toMap());
      _loadUsers();
    }
  }

  // Delete user
  Future<void> deleteUser(String userId) async {
    if (!_userBox.isOpen) {
      await _initBox();
    }

    // Hapus foto profil user jika ada
    final user = getUserById(userId);
    if (user?.profileImagePath != null) {
      await ImageService.deleteImage(user!.profileImagePath);
    }

    await _userBox.delete(userId);
    _loadUsers();
  }

  // Get user by ID - HANYA SATU METHOD INI YANG DIPERTAHANKAN
  User? getUserById(String id) {
    if (!_userBox.isOpen) return null;

    try {
      final userMap = _userBox.get(id);
      if (userMap is Map) {
        return User.fromMap(Map<String, dynamic>.from(userMap));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get all users
  List<User> getAllUsers() {
    final List<User> users = [];

    if (!_userBox.isOpen) return users;

    for (var key in _userBox.keys) {
      final userMap = _userBox.get(key);
      if (userMap is Map) {
        final user = User.fromMap(Map<String, dynamic>.from(userMap));
        users.add(user);
      }
    }
    return users;
  }

  // Method untuk update role user (khusus admin)
  Future<void> updateUserRole(String userId, String newRole) async {
    if (!_userBox.isOpen) {
      await _initBox();
    }

    final user = getUserById(userId);
    if (user != null) {
      final updatedUser = user.copyWith(
        role: newRole,
        updatedAt: Helpers.formatDateTime(DateTime.now()),
      );
      await _userBox.put(userId, updatedUser.toMap());
      _loadUsers();

      print('Updated user ${user.username} role to $newRole');
    }
  }

  // Method untuk set admin role berdasarkan email
  Future<void> setAdminByEmail(String email) async {
    if (!_userBox.isOpen) {
      await _initBox();
    }

    for (var key in _userBox.keys) {
      final userMap = _userBox.get(key);
      if (userMap is Map) {
        final user = User.fromMap(Map<String, dynamic>.from(userMap));
        if (user.email == email) {
          final updatedUser = user.copyWith(
            role: 'admin',
            updatedAt: Helpers.formatDateTime(DateTime.now()),
          );
          await _userBox.put(user.id, updatedUser.toMap());
          _loadUsers();
          print('Set ${user.username} as admin');
          return;
        }
      }
    }
    print('User with email $email not found');
  }
}
