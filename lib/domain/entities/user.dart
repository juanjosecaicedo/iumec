class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final String? color;
  final bool isActive;
  final List<String> roles;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    this.color,
    this.isActive = true,
    this.roles = const [],
  });
}
