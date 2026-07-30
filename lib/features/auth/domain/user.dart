final class AuthUser {
  final String id;
  final String username;
  final String? name;
  final String? email;
  final String? phone;
  final DateTime createdAt;

  const AuthUser({
    required this.id,
    required this.username,
    this.name,
    this.email,
    this.phone,
    required this.createdAt,
  });

  AuthUser copyWith({
    String? id,
    String? username,
    String? name,
    String? email,
    String? phone,
    DateTime? createdAt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
