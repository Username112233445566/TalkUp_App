class UserModel {
  final String id;
  final String phone;
  final String? username;
  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final bool isOnline;
  final DateTime? lastSeenAt;
  final bool isVerified;

  const UserModel({
    required this.id,
    required this.phone,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    required this.bio,
    required this.isOnline,
    required this.lastSeenAt,
    required this.isVerified,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String,
      username: json['username'] as String?,
      displayName: json['display_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      isOnline: (json['is_online'] as bool?) ?? false,
      lastSeenAt: json['last_seen_at'] != null
          ? DateTime.parse(json['last_seen_at'] as String)
          : null,
      isVerified: (json['is_verified'] as bool?) ?? false,
    );
  }
}