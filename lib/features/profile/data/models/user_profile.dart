class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    this.displayName,
    this.avatarUrl,
    this.isVerified,
    this.createdAt,
  });

  final int id;
  final String username;
  final String email;
  final String? displayName;
  final String? avatarUrl;
  final bool? isVerified;
  final DateTime? createdAt;

  String get name {
    final value = displayName?.trim();

    return value == null || value.isEmpty ? username : value;
  }

  Uri? get avatarUri {
    final uri = Uri.tryParse(avatarUrl ?? '');

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return null;
    }

    return uri;
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final createdAt = json['created_at'];

    return UserProfile(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isVerified: json['is_verified'] as bool?,
      createdAt: createdAt is String ? DateTime.tryParse(createdAt) : null,
    );
  }
}
