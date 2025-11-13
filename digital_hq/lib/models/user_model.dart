class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final String phone;
  final String password;
  final DateTime createdAt;
  final bool isActive;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.phone,
    required this.password,
    required this.createdAt,
    required this.isActive,
  });

  bool get isAdmin => role == 'admin';
  bool get isEmployee => role == 'employee';
  bool get isManager => role == 'manager';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'employee',
      department: json['department'] ?? '',
      phone: json['phone'] ?? '',
      password: json['password'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'department': department,
      'phone': phone,
      'password': password,
      'createdAt': createdAt.toString(),
      'isActive': isActive,
    };
  }
}
