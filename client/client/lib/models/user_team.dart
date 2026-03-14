class UserTeam {
  final String id;
  final String userId;
  final String teamId;
  final String? role;
  final DateTime joinedAt;
  final bool isActive;

  UserTeam({
    required this.id,
    required this.userId,
    required this.teamId,
    this.role,
    required this.joinedAt,
    this.isActive = true,
  });

  UserTeam copyWith({
    String? id,
    String? userId,
    String? teamId,
    String? role,
    DateTime? joinedAt,
    bool? isActive,
  }) {
    return UserTeam(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      teamId: teamId ?? this.teamId,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'teamId': teamId,
      'role': role,
      'joinedAt': joinedAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory UserTeam.fromJson(Map<String, dynamic> json) {
    return UserTeam(
      id: json['id'],
      userId: json['userId'],
      teamId: json['teamId'],
      role: json['role'],
      joinedAt: DateTime.parse(json['joinedAt']),
      isActive: json['isActive'] ?? true,
    );
  }
}
