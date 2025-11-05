import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../routes/auth_provider.dart';
import '../../routes/user_provider.dart';
import '../../utils/helper.dart';
import '../../widgets/drawer.dart';
import '../../widgets/profile_image_picker.dart';
import 'edit_user.dart';

class UserManagementPage extends StatelessWidget {
  const UserManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final authState = Provider.of<AuthState>(context);
    final userManagementState = Provider.of<UserManagementState>(context);

    // Debug: print semua user
    WidgetsBinding.instance.addPostFrameCallback((_) {
      userManagementState.printAllUsers();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        backgroundColor: Colors.transparent,
      ),
      // Gunakan AppDrawer yang reusable
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditUserPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body:
          userManagementState.users.isEmpty
              ? const Center(
                child: Text('No users found', style: TextStyle(fontSize: 18)),
              )
              : ListView.builder(
                itemCount: userManagementState.users.length,
                itemBuilder: (context, index) {
                  final user = userManagementState.users[index];
                  return UserCard(user: user);
                },
              ),
    );
  }
}

class UserCard extends StatelessWidget {
  final User user;

  const UserCard({super.key, required this.user});

  // Method untuk menentukan warna berdasarkan gender
  Color _getCardColor(String gender) {
    switch (gender.toLowerCase()) {
      case 'female':
        return Colors.pink.shade50;
      case 'male':
        return Colors.blue.shade50;
      default:
        return Colors.grey.shade50;
    }
  }

  Color _getBorderColor(String gender) {
    switch (gender.toLowerCase()) {
      case 'female':
        return Colors.pink;
      case 'male':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userManagementState = Provider.of<UserManagementState>(
      context,
      listen: false,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _getBorderColor(user.gender), width: 2),
      ),
      elevation: 3,
      color: _getCardColor(user.gender),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar dengan foto profil
            GestureDetector(
              onTap: () => _showProfileImageDialog(context, user),
              child: CircleAvatar(
                radius: 28,
                backgroundColor: _getBorderColor(user.gender),
                backgroundImage:
                    user.profileImagePath != null
                        ? FileImage(File(user.profileImagePath!))
                        : null,
                child:
                    user.profileImagePath == null
                        ? Text(
                          Helpers.getInitials(user.username),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        )
                        : null,
              ),
            ),
            const SizedBox(width: 12),

            // User info
            // User info - TAMBAHKAN ROLE DI SINI
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        user.username,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Badge untuk admin
                      if (user.isAdmin)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'ADMIN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(user.email, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text("Age: ${user.age} | Gender: ${user.gender}"),
                  const SizedBox(height: 4),
                  Text(
                    "Role: ${user.role} | Updated: ${Helpers.formatDisplayDateTime(user.updatedAt)}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

            // Action buttons - NONAKTIFKAN DELETE UNTUK ADMIN
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddEditUserPage(user: user),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed:
                      user.isAdmin
                          ? null // Nonaktifkan delete untuk admin
                          : () {
                            _showDeleteDialog(
                              context,
                              userManagementState,
                              user,
                            );
                          },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _showProfileImageDialog(BuildContext context, User user) {
  showDialog(
    context: context,
    builder: (context) => _UserProfileImageDialog(user: user),
  );
}

void _showDeleteDialog(
  BuildContext context,
  UserManagementState userManagementState,
  User user,
) {
  showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          title: const Text('Delete User'),
          content: Text('Are you sure you want to delete ${user.username}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                userManagementState.deleteUser(user.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${user.username} deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
  );
}

// StatefulWidget untuk dialog profile image user
class _UserProfileImageDialog extends StatefulWidget {
  final User user;

  const _UserProfileImageDialog({required this.user});

  @override
  State<_UserProfileImageDialog> createState() =>
      _UserProfileImageDialogState();
}

class _UserProfileImageDialogState extends State<_UserProfileImageDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${widget.user.username}\'s Profile Picture',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ProfileImagePicker(
              currentImagePath: widget.user.profileImagePath,
              userId: widget.user.id,
              onImageSelected: (imagePath) async {
                final userManagementState = Provider.of<UserManagementState>(
                  context,
                  listen: false,
                );
                final authState = Provider.of<AuthState>(
                  context,
                  listen: false,
                );

                await userManagementState.updateUserProfileImage(
                  widget.user.id,
                  imagePath,
                );

                // Update current user jika yang diubah adalah user yang login
                if (authState.currentUser?.id == widget.user.id) {
                  final updatedUser = widget.user.copyWith(
                    profileImagePath: imagePath,
                  );
                  authState.updateCurrentUser(updatedUser);
                }

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile picture updated successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              size: 200,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}
