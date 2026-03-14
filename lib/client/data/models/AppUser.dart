import 'package:flutter_bookingtable/client/data/models/UserRole.dart';

class AppUser {
  final String id;
  final String? email;
  final String? address;
  final String name;
  final String role; // admin | staff | waiter ...
  final String? avatarUrl;

  AppUser({
    required this.id,
    required this.name,
    required this.role,
    this.address,
    this.email,
    this.avatarUrl,
  });

  factory AppUser.fromMap(Map<String, dynamic> map, String id) {
    return AppUser(
      id: id,
      name: (map['name'] ?? '') as String,
      role: (map['role'] ?? userRoleToString(UserRole.user)) as String,
      email: map['email'] as String?,
      avatarUrl: map['avatarUrl'] as String?,
      address: map['address'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'role': role,
    'email': email,
    'avatarUrl': avatarUrl,
    'address': address,
  };

  AppUser copyWith({String? name, String? role, String? avatarUrl, String? address}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      address: address ?? this.address,
    );
  }
}
