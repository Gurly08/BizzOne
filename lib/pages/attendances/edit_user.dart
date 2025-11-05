import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../routes/auth_provider.dart';
import '../../routes/user_provider.dart';
import '../../utils/helper.dart';
import '../../utils/valdate.dart';
import '../../widgets/profile_image_picker.dart';

class AddEditUserPage extends StatefulWidget {
  final User? user;

  const AddEditUserPage({super.key, this.user});

  @override
  State<AddEditUserPage> createState() => _AddEditUserPageState();
}

class _AddEditUserPageState extends State<AddEditUserPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();
  String _selectedGender = 'Male';
  String? _profileImagePath;
  String _selectedRole = 'user';
  bool _obscurePassword = true;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.user != null;
    if (_isEdit) {
      _usernameController.text = widget.user!.username;
      _emailController.text = widget.user!.email;
      _passwordController.text = widget.user!.password;
      _ageController.text = widget.user!.age.toString();
      _selectedGender = widget.user!.gender;
      _profileImagePath = widget.user!.profileImagePath;
      _selectedRole = widget.user!.role;
    }
  }

  void _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    final userManagementState = Provider.of<UserManagementState>(
      context,
      listen: false,
    );

    final user = User(
      id: _isEdit ? widget.user!.id : Helpers.generateId(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      age: int.parse(_ageController.text),
      gender: _selectedGender,
      createdAt:
          _isEdit
              ? widget.user!.createdAt
              : Helpers.formatDateTime(DateTime.now()),
      updatedAt: Helpers.formatDateTime(DateTime.now()),
      profileImagePath: _profileImagePath,
      role: _selectedRole,
    );

    if (_isEdit) {
      await userManagementState.updateUser(user);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      await userManagementState.createUser(user);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit User' : 'Add User')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ProfileImagePicker(
                currentImagePath: _profileImagePath,
                userId: _isEdit ? widget.user!.id : 'temp',
                onImageSelected: (imagePath) {
                  setState(() {
                    _profileImagePath = imagePath;
                  });
                },
                size: 100,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: Validators.validateUsername,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                obscureText: _obscurePassword,
                validator: _isEdit ? null : Validators.validatePassword,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                keyboardType: TextInputType.number,
                validator: Validators.validateAge,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                items:
                    ['Male', 'Female', 'Other']
                        .map(
                          (gender) => DropdownMenuItem(
                            value: gender,
                            child: Text(gender),
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
                validator: Validators.validateGender,
              ),
              const SizedBox(height: 16),
              // Role Dropdown - HANYA TAMPIL JIKA ADMIN YANG SEDANG LOGIN
              Consumer<AuthState>(
                builder: (context, authState, child) {
                  if (authState.currentUser?.isAdmin == true) {
                    return DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Role',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.admin_panel_settings),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'user',
                          child: Row(
                            children: [
                              const Icon(Icons.person, color: Colors.grey),
                              const SizedBox(width: 8),
                              const Text('User'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'admin',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.admin_panel_settings,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              const Text('Admin'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedRole = value!;
                        });
                      },
                    );
                  } else {
                    return const SizedBox(); // Sembunyikan jika bukan admin
                  }
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveUser,
                  child: Text(_isEdit ? 'Update User' : 'Create User'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    super.dispose();
  }
}
