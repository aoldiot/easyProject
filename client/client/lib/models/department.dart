class Department {
  final String id;
  final String name;
  final String? parentId;
  final int level;
  final List<String> userIds;
  final DateTime createTime;
  final DateTime updateTime;

  Department({
    required this.id,
    required this.name,
    this.parentId,
    required this.level,
    List<String>? userIds,
    required this.createTime,
    required this.updateTime,
  }) : userIds = userIds ?? [];

  Department copyWith({
    String? id,
    String? name,
    String? parentId,
    int? level,
    List<String>? userIds,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return Department(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      level: level ?? this.level,
      userIds: userIds ?? this.userIds,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'parentId': parentId,
      'level': level,
      'userIds': userIds,
      'createTime': createTime.toIso8601String(),
      'updateTime': updateTime.toIso8601String(),
    };
  }

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id'],
      name: json['name'],
      parentId: json['parentId'],
      level: json['level'],
      userIds: List<String>.from(json['userIds'] ?? []),
      createTime: DateTime.parse(json['createTime']),
      updateTime: DateTime.parse(json['updateTime']),
    );
  }
}
