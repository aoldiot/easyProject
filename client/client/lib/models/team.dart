class Team {
  final String id;
  final String name;
  final String? description;
  final String ownerId;
  final bool isActive;
  final DateTime createTime;
  final DateTime updateTime;

  Team({
    required this.id,
    required this.name,
    this.description,
    required this.ownerId,
    this.isActive = true,
    required this.createTime,
    required this.updateTime,
  });

  Team copyWith({
    String? id,
    String? name,
    String? description,
    String? ownerId,
    bool? isActive,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return Team(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      ownerId: ownerId ?? this.ownerId,
      isActive: isActive ?? this.isActive,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'ownerId': ownerId,
      'isActive': isActive,
      'createTime': createTime.toIso8601String(),
      'updateTime': updateTime.toIso8601String(),
    };
  }

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      ownerId: json['ownerId'],
      isActive: json['isActive'] ?? true,
      createTime: DateTime.parse(json['createTime']),
      updateTime: DateTime.parse(json['updateTime']),
    );
  }
}
