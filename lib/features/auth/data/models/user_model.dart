import 'package:equatable/equatable.dart';

/// User Model
class UserModel extends Equatable {
  final int id;
  final String email;
  final String? phone;
  final String fullName;
  final String role;
  final String? avatarUrl;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.email,
    this.phone,
    required this.fullName,
    required this.role,
    this.avatarUrl,
    this.isActive = true,
  });

  /// Get first name from full name
  String get firstName => fullName.split(' ').first;

  /// Check if user is a parent
  bool get isParent => role == 'parent';

  /// Check if user is a teacher
  bool get isTeacher => role == 'teacher';

  /// Check if user is an admin
  bool get isAdmin => role == 'admin';

  /// Create from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      email: json['email'] as String,
      phone: json['phone'] as String?,
      fullName: json['full_name'] as String,
      role: json['role'] as String,
      avatarUrl: json['avatar_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'full_name': fullName,
      'role': role,
      'avatar_url': avatarUrl,
      'is_active': isActive,
    };
  }

  /// Copy with
  UserModel copyWith({
    int? id,
    String? email,
    String? phone,
    String? fullName,
    String? role,
    String? avatarUrl,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, email, fullName, role];
}
