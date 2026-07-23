import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.phone,
    super.avatar,
    super.color,
    super.isActive,
    super.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    final rawRoles = attrs['roles'] as List<dynamic>? ?? [];
    return UserModel(
      id: json['id'].toString(),
      name: attrs['name'] as String? ?? '',
      email: attrs['email'] as String? ?? '',
      phone: attrs['phone'] as String?,
      avatar: attrs['avatar'] as String?,
      color: attrs['color'] as String?,
      isActive: attrs['is_active'] as bool? ?? true,
      roles: rawRoles
          .whereType<Map<String, dynamic>>()
          .map((r) => r['name'] as String? ?? '')
          .where((r) => r.isNotEmpty)
          .toList(),
    );
  }
}
