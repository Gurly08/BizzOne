class User {
  final String id;
  final String username;
  final String email;
  final String password;
  final int age;
  final String gender;
  final String createdAt;
  final String updatedAt;
  final String? profileImagePath;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.age,
    required this.gender,
    required this.createdAt,
    required this.updatedAt,
    this.profileImagePath,
    this.role = 'user',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'age': age,
      'gender': gender,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'profileImagePath': profileImagePath, 
      'role': role,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      age: map['age'] ?? 0,
      gender: map['gender'] ?? '',
      createdAt: map['createdAt'] ?? '',
      updatedAt: map['updatedAt'] ?? '',
      profileImagePath: map['profileImagePath'], 
      role: map['role'] ?? 'user',
    );
  }

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? password,
    int? age,
    String? gender,
    String? createdAt,
    String? updatedAt,
    String? profileImagePath, 
    String? role,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      role: role ?? this.role,
    );
  }
  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';
}