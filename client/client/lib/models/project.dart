class Project {
  final String id;
  final String name;
  final String identifier; // 项目标识符
  final String? description;
  final String? projectLead; // 项目负责人ID
  final DateTime? startTime;
  final DateTime? endTime;
  final List<String> members; // 项目成员ID列表
  final String status;
  final String priority;
  final String? pointsFormulaId; // 绑定的积分公式ID
  final DateTime createTime;
  final DateTime updateTime;

  const Project({
    required this.id,
    required this.name,
    required this.identifier,
    this.description,
    this.projectLead,
    this.startTime,
    this.endTime,
    this.members = const [],
    this.status = 'todo',
    this.priority = 'medium',
    this.pointsFormulaId,
    required this.createTime,
    required this.updateTime,
  });

  // 从Appwrite文档创建项目对象（已废弃，使用 Manifest）
  factory Project.fromDocument(Map<String, dynamic> doc) {
    return Project(
      id: doc['\$id'] ?? '',
      name: doc['name'] ?? '',
      identifier: doc['identifier'] ?? '',
      description: doc['description'],
      projectLead: doc['projectLeadId'],
      startTime: doc['startDate'] != null ? DateTime.parse(doc['startDate']) : null,
      endTime: doc['endDate'] != null ? DateTime.parse(doc['endDate']) : null,
      members: List<String>.from(doc['memberIds'] ?? []),
      status: doc['status'] ?? 'todo',
      priority: doc['priority'] ?? 'medium',
      pointsFormulaId: doc['pointsFormulaId'],
      createTime: DateTime.parse(doc['\$createdAt'] ?? DateTime.now().toIso8601String()),
      updateTime: DateTime.parse(doc['\$updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  // 提取积分公式ID的辅助方法
  static String? _extractPointsFormulaId(Map<String, dynamic> data) {
    // 首先尝试直接获取ID字段
    if (data['pointsFormulasId'] != null) {
      return data['pointsFormulasId'].toString();
    }
    if (data['pointsFormulaId'] != null) {
      return data['pointsFormulaId'].toString();
    }
    
    // 如果包含关联对象，尝试从对象中提取ID
    if (data['pointsFormulas'] != null) {
      final pointsFormulas = data['pointsFormulas'];
      if (pointsFormulas is Map<String, dynamic> && pointsFormulas['id'] != null) {
        return pointsFormulas['id'].toString();
      }
    }
    
    return null;
  }

  // 从Manifest API响应创建项目对象
  factory Project.fromMap(Map<String, dynamic> data) {
    try {
      // 安全地处理 members 字段
      List<String> membersList = [];
      if (data['members'] != null) {
        if (data['members'] is String) {
          final String membersStr = data['members'] as String;
          membersList = membersStr
              .split(',')
              .where((String m) => m.isNotEmpty)
              .toList();
        } else if (data['members'] is List) {
          membersList = (data['members'] as List).map((e) => e.toString()).toList();
        }
      }

      // 安全地处理日期字段
      DateTime? startTime;
      if (data['startTime'] != null) {
        try {
          final dateStr = data['startTime'].toString();
          // 处理只有日期的格式 (YYYY-MM-DD)
          if (dateStr.length == 10) {
            startTime = DateTime.parse('${dateStr}T00:00:00.000Z');
          } else {
            startTime = DateTime.parse(dateStr);
          }
        } catch (e) {
          startTime = null;
        }
      }

      DateTime? endTime;
      if (data['endTime'] != null) {
        try {
          final dateStr = data['endTime'].toString();
          // 处理只有日期的格式 (YYYY-MM-DD)
          if (dateStr.length == 10) {
            endTime = DateTime.parse('${dateStr}T00:00:00.000Z');
          } else {
            endTime = DateTime.parse(dateStr);
          }
        } catch (e) {
          endTime = null;
        }
      }

      final project = Project(
        id: data['id']?.toString() ?? '',
        name: data['name']?.toString() ?? '',
        identifier: data['identifier']?.toString() ?? '',
        description: data['description']?.toString(),
        projectLead: data['projectLead']?.toString(),
        startTime: startTime,
        endTime: endTime,
        members: membersList,
        status: data['status']?.toString() ?? 'todo',
        priority: data['priority']?.toString() ?? 'medium',
        pointsFormulaId: _extractPointsFormulaId(data),
        createTime: DateTime.now(),
        updateTime: DateTime.now(),
      );
      
      return project;
    } catch (e, stackTrace) {
      rethrow;
    }
  }

  // 转换为Appwrite文档格式（已废弃，使用 Manifest）
  Map<String, dynamic> toDocument() {
    return {
      'name': name,
      'identifier': identifier,
      'updateTime': updateTime.toIso8601String(),
      'description': description,
      'projectLeadId': projectLead,
      'startDate': startTime?.toIso8601String(),
      'endDate': endTime?.toIso8601String(),
      'memberIds': members,
      'status': status,
      'priority': priority,
      'pointsFormulaId': pointsFormulaId,
    };
  }

  // 转换为Manifest API格式
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'identifier': identifier,
      'description': description,
      'projectLead': projectLead,
      'startTime': startTime?.toIso8601String().split('T')[0], // 只发送日期部分
      'endTime': endTime?.toIso8601String().split('T')[0], // 只发送日期部分
      'members': members.join(','),
      'status': status,
      'priority': priority,
      'pointsFormulasId': pointsFormulaId, // 始终包含积分公式字段，允许为null来清空绑定
    };
    
    return map;
  }

  // 复制并修改项目对象
  Project copyWith({
    String? id,
    String? name,
    String? identifier,
    String? description,
    String? projectLead,
    DateTime? startTime,
    DateTime? endTime,
    List<String>? members,
    String? status,
    String? priority,
    String? pointsFormulaId,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      identifier: identifier ?? this.identifier,
      description: description ?? this.description,
      projectLead: projectLead ?? this.projectLead,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      members: members ?? this.members,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      pointsFormulaId: pointsFormulaId ?? this.pointsFormulaId,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }
}

// 项目状态枚举
enum ProjectStatus {
  active('进行中'),
  completed('已完成'),
  paused('已暂停'),
  archived('已归档');

  const ProjectStatus(this.displayName);
  final String displayName;
}

// 项目优先级枚举
enum ProjectPriority {
  low('低'),
  medium('中'),
  high('高'),
  urgent('紧急');

  const ProjectPriority(this.displayName);
  final String displayName;
}