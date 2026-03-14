class DefectRemark {
  final String id;
  final String defectId;
  final String content;
  final String userId;
  final String userName;
  final DateTime createTime;
  final String tenantId;

  const DefectRemark({
    required this.id,
    required this.defectId,
    required this.content,
    required this.userId,
    required this.userName,
    required this.createTime,
    required this.tenantId,
  });

  DefectRemark copyWith({
    String? id,
    String? defectId,
    String? content,
    String? userId,
    String? userName,
    DateTime? createTime,
    String? tenantId,
  }) {
    return DefectRemark(
      id: id ?? this.id,
      defectId: defectId ?? this.defectId,
      content: content ?? this.content,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      createTime: createTime ?? this.createTime,
      tenantId: tenantId ?? this.tenantId,
    );
  }

  factory DefectRemark.fromDocument(Map<String, dynamic> doc) {
    return DefectRemark(
      id: doc['\$id'] ?? '',
      defectId: doc['defectId'] ?? '',
      content: doc['content'] ?? '',
      userId: doc['userId'] ?? '',
      userName: doc['userName'] ?? '',
      createTime: DateTime.parse(doc['createTime'] ?? DateTime.now().toIso8601String()),
      tenantId: doc['tenantId'] ?? '',
    );
  }

  Map<String, dynamic> toDocument({required String tenantId}) {
    final data = <String, dynamic>{
      'defectId': defectId,
      'content': content,
      'userId': userId,
      'userName': userName,
      'createTime': createTime.toIso8601String(),
      'tenantId': tenantId,
    };
    return data;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'defectId': defectId,
      'content': content,
      'userId': userId,
      'userName': userName,
      'createTime': createTime.toIso8601String(),
      'tenantId': tenantId,
    };
  }

  factory DefectRemark.fromMap(Map<String, dynamic> map) {
    return DefectRemark(
      id: map['id'] ?? '',
      defectId: map['defectId'] ?? '',
      content: map['content'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      createTime: DateTime.parse(map['createTime'] ?? DateTime.now().toIso8601String()),
      tenantId: map['tenantId'] ?? '',
    );
  }

  @override
  String toString() {
    return 'DefectRemark(id: $id, defectId: $defectId, content: $content, userId: $userId, userName: $userName, createTime: $createTime, tenantId: $tenantId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DefectRemark &&
        other.id == id &&
        other.defectId == defectId &&
        other.content == content &&
        other.userId == userId &&
        other.userName == userName &&
        other.createTime == createTime &&
        other.tenantId == tenantId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        defectId.hashCode ^
        content.hashCode ^
        userId.hashCode ^
        userName.hashCode ^
        createTime.hashCode ^
        tenantId.hashCode;
  }
}
