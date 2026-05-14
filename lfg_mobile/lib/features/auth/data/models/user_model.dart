class UserModel {
  final String id;
  final String username;
  final String email;
  final String bio;
  final double honor;
  final List<String> personalityTags;
  final Map<String, String> socialAccounts;
  final Map<String, String> gameRanks;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.bio,
    required this.honor,
    required this.personalityTags,
    required this.socialAccounts,
    required this.gameRanks,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      bio: json['bio'] ?? '',
      honor: (json['honor'] as num?)?.toDouble() ?? 5.0,
      personalityTags: List<String>.from(json['personalityTags'] ?? []),
      socialAccounts: Map<String, String>.from(json['socialAccounts'] ?? {}),
      gameRanks: Map<String, String>.from(json['gameRanks'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'bio': bio,
      'honor': honor,
      'personalityTags': personalityTags,
      'socialAccounts': socialAccounts,
      'gameRanks': gameRanks,
    };
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? bio,
    double? honor,
    List<String>? personalityTags,
    Map<String, String>? socialAccounts,
    Map<String, String>? gameRanks,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      honor: honor ?? this.honor,
      personalityTags: personalityTags ?? this.personalityTags,
      socialAccounts: socialAccounts ?? this.socialAccounts,
      gameRanks: gameRanks ?? this.gameRanks,
    );
  }
}
