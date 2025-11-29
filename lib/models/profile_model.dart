class ProfileModel {
  final String id;
  final String userId;
  final String? fullName;
  final String? bio;
  final String? avatarUrl;
  final String? skinType;
  final int glowPoints;
  final int glowLevel;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProfileModel({
    required this.id,
    required this.userId,
    this.fullName,
    this.bio,
    this.avatarUrl,
    this.skinType,
    this.glowPoints = 0,
    this.glowLevel = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      fullName: json['full_name'],
      bio: json['bio'],
      avatarUrl: json['avatar_url'],
      skinType: json['skin_type'],
      glowPoints: json['glow_points'] ?? 0,
      glowLevel: json['glow_level'] ?? 1,
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'full_name': fullName,
      'bio': bio,
      'avatar_url': avatarUrl,
      'skin_type': skinType,
      'glow_points': glowPoints,
      'glow_level': glowLevel,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  ProfileModel copyWith({
    String? fullName,
    String? bio,
    String? avatarUrl,
    String? skinType,
    int? glowPoints,
    int? glowLevel,
  }) {
    return ProfileModel(
      id: id,
      userId: userId,
      fullName: fullName ?? this.fullName,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      skinType: skinType ?? this.skinType,
      glowPoints: glowPoints ?? this.glowPoints,
      glowLevel: glowLevel ?? this.glowLevel,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
