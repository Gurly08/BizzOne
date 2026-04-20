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
      child: SafeArea(
        child: Column(
          children: [
            // Header user
            Consumer<AuthState>(
              builder: (context, authState, child) {
                return UserAccountsDrawerHeader(
                  accountName: Text(authState.currentUser?.username ?? 'User'),
                  accountEmail: Text(authState.currentUser?.email ?? ''),
                  currentAccountPicture: GestureDetector(
                    onTap: () =>
                        _showProfileImageDialog(context, authState.currentUser!),
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      backgroundImage:
                          authState.currentUser?.profileImagePath != null
                              ? FileImage(
                                  File(authState.currentUser!.profileImagePath!),
                                )
                              : null,
                      child: authState.currentUser?.profileImagePath == null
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

            // List menu (dibuat scrollable)
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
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
                  ListTile(
                    leading: const Icon(Icons.point_of_sale),
                    title: const Text('Kasir'),
                    onTap: () => Navigator.pushReplacementNamed(context, '/kasir'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.receipt_long),
                    title: const Text('Log Selling'),
                    onTap: () => Navigator.pushReplacementNamed(context, '/log'),
                  ),

                  // Menu admin
                  if (authState.currentUser?.email == 'admin@example.com') ...[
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
                      leading: const Icon(Icons.calendar_view_day,
                          color: Colors.blue),
                      title: const Text('Absensi Semua User'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/admin-attendance');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.stacked_bar_chart_rounded, color: Colors.blue),
                      title: const Text('Dashboard'),
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, '/dashboard'),
                    ),
                    ListTile(
                      leading:
                          const Icon(Icons.warehouse_outlined, color: Colors.blue),
                      title: const Text('Gudang'),
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, '/gudang'),
                    ),
                    ListTile(
                      leading:
                          const Icon(Icons.category_outlined, color: Colors.blue),
                      title: const Text('Category'),
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, '/category'),
                    ),
                  ],

                  const Divider(),

                  // Logout
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title:
                        const Text('Logout', style: TextStyle(color: Colors.red)),
                    onTap: () {
                      _showLogoutConfirmationDialog(context, authState);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirmationDialog(
      BuildContext context, AuthState authState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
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

  void _performLogout(BuildContext context, AuthState authState) {
    Navigator.pop(context);
    authState.logout();
    Navigator.pushReplacementNamed(context, '/login');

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
            Text('Profile Picture', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            ProfileImagePicker(
              currentImagePath: widget.user.profileImagePath,
              userId: widget.user.id,
              onImageSelected: (imagePath) async {
                final authState = Provider.of<AuthState>(context, listen: false);
                final updatedUser = widget.user.copyWith(profileImagePath: imagePath);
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
