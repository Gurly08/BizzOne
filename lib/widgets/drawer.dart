import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../routes/auth_provider.dart';
import '../utils/helper.dart';
import 'profile_image_picker.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = Provider.of<AuthState>(context);

    return Drawer(
      child: Column(
        children: [
          // Gunakan Consumer untuk auto update ketika authState berubah
          Consumer<AuthState>(
            builder: (context, authState, child) {
              return UserAccountsDrawerHeader(
                accountName: Text(authState.currentUser?.username ?? 'User'),
                accountEmail: Text(authState.currentUser?.email ?? ''),
                currentAccountPicture: GestureDetector(
                  onTap:
                      () => _showProfileImageDialog(
                        context,
                        authState.currentUser!,
                      ),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    backgroundImage:
                        authState.currentUser?.profileImagePath != null
                            ? FileImage(
                              File(authState.currentUser!.profileImagePath!),
                            )
                            : null,
                    child:
                        authState.currentUser?.profileImagePath == null
                            ? Text(
                              Helpers.getInitials(
                                authState.currentUser?.username ?? 'U',
                              ),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                            : null,
                  ),
                ),
              );
            },
          ),

          // Menu Items
          _buildMenuItems(context, authState),
        ],
      ),
    );
  }

  // Di dalam _buildMenuItems method, tambahkan setelah menu lainnya:
  Widget _buildMenuItems(BuildContext context, AuthState authState) {
    return Expanded(
      child: Column(
        children: [
          // Navigation Items
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profil & Absensi'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile');
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Riwayat Absensi Saya'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/attendance');
            },
          ),

          // Admin Only Menu
          if (authState.currentUser?.email == 'admin@example.com') ...[
            // Ganti dengan logic admin yang sesuai
            const Divider(),
            const ListTile(
              title: Text(
                'Admin Menu',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.people, color: Colors.blue),
              title: const Text('Manajemen User'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/user-management');
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_view_day, color: Colors.blue),
              title: const Text('Absensi Semua User'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/admin-attendance');
              },
            ),
          ],

          const Divider(),

          // Logout button di bagian bawah
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              _showLogoutConfirmationDialog(context, authState);
            },
          ),
        ],
      ),
    );
  }

  // Method untuk menampilkan dialog konfirmasi logout
  void _showLogoutConfirmationDialog(
    BuildContext context,
    AuthState authState,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'Logout',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
            ),
            content: const Text(
              'Are you sure you want to logout?',
              style: TextStyle(fontSize: 16),
            ),
            icon: const Icon(Icons.logout, color: Colors.red, size: 40),
            actions: [
              // Cancel button
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Tutup dialog
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              // Logout button
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Tutup dialog
                  _performLogout(context, authState);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Logout'),
              ),
            ],
          ),
    );
  }

  // Method untuk melakukan logout
  void _performLogout(BuildContext context, AuthState authState) {
    Navigator.pop(context); // Close drawer
    authState.logout();
    Navigator.pushReplacementNamed(context, '/login');

    // Tampilkan snackbar konfirmasi
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('You have been logged out successfully'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showProfileImageDialog(BuildContext context, User user) {
    showDialog(
      context: context,
      builder: (context) => _ProfileImageDialog(user: user),
    );
  }
}

// StatefulWidget untuk dialog profile image di drawer
class _ProfileImageDialog extends StatefulWidget {
  final User user;

  const _ProfileImageDialog({required this.user});

  @override
  State<_ProfileImageDialog> createState() => _ProfileImageDialogState();
}

class _ProfileImageDialogState extends State<_ProfileImageDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Profile Picture',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ProfileImagePicker(
              currentImagePath: widget.user.profileImagePath,
              userId: widget.user.id,
              onImageSelected: (imagePath) async {
                final authState = Provider.of<AuthState>(
                  context,
                  listen: false,
                );

                // Update current user profile image
                final updatedUser = widget.user.copyWith(
                  profileImagePath: imagePath,
                );
                authState.updateCurrentUser(updatedUser);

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
