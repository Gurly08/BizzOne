import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../routes/user_provider.dart';

class SetAdminPage extends StatelessWidget {
  const SetAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userManagementState = Provider.of<UserManagementState>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Set Admin Role')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                userManagementState.setAdminByEmail('admin@example.com');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Admin role set for admin@example.com')),
                );
              },
              child: const Text('Set admin@example.com as Admin'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                userManagementState.printAllUsers();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Check console for all users')),
                );
              },
              child: const Text('Print All Users (Debug)'),
            ),
          ],
        ),
      ),
    );
  }
}