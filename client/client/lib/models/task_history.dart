class TaskHistory {
  final String id;
  final String taskId;
  final TaskHistoryAction action;
  final String description;
  final String? comment; // 富文本评论内容
  final DateTime createdAt;
  final String userId;
  final String? userName; // 用户名称，用于显示

  const TaskHistory({
    required this.id,
    required this.taskId,
    required this.action,
    required this.description,
    this.comment,
    required this.createdAt,
    required this.userId,
    this.userName,
  });

  TaskHistory copyWith({
    String? id,
    String? taskId,
    TaskHistoryAction? action,
    String? description,
    String? comment,
    DateTime? createdAt,
    String? userId,
    String? userName,
  }) {
    return TaskHistory(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      action: action ?? this.action,
      description: description ?? this.description,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
    );
  }

  // 从 Manifest API 响应创建 TaskHistory
  factory TaskHistory.fromMap(Map<String, dynamic> data) {
    final String rawAction = (data['action'] as String?) ?? 'update';
    final TaskHistoryAction mappedAction = _mapActionFromServer(rawAction);
    
    // 解析创建时间，支持多种格式
    DateTime parseCreatedAt() {
      // 优先使用 createdTime 字段
      if (data['createdTime'] != null) {
        try {
          final dateTime = DateTime.parse(data['createdTime'].toString());
          // 如果是 UTC 时间（以 Z 结尾），转换为本地时间
          return dateTime.isUtc ? dateTime.toLocal() : dateTime;
        } catch (e) {
          print('解析 createdTime 失败: ${data['createdTime']}, 错误: $e');
        }
      }
      
      // 备用字段 createdAt
      if (data['createdAt'] != null) {
        try {
          final dateTime = DateTime.parse(data['createdAt'].toString());
          return dateTime.isUtc ? dateTime.toLocal() : dateTime;
        } catch (e) {
          print('解析 createdAt 失败: ${data['createdAt']}, 错误: $e');
        }
      }
      
      // 备用字段 created_at
      if (data['created_at'] != null) {
        try {
          final dateTime = DateTime.parse(data['created_at'].toString());
          return dateTime.isUtc ? dateTime.toLocal() : dateTime;
        } catch (e) {
          print('解析 created_at 失败: ${data['created_at']}, 错误: $e');
        }
      }
      
      // 如果都没有或解析失败，使用当前时间
      print('警告: 无法解析时间戳，使用当前时间。数据: $data');
      return DateTime.now().toLocal();
    }
    
    // 解析用户名，支持多种数据结构
    String? parseUserName() {
      print('🔍 解析用户名，数据: $data');
      
      // 直接从数据中获取用户名
      if (data['userName'] != null) {
        print('🔍 找到userName字段: ${data['userName']}');
        return data['userName'].toString();
      }
      
      // 从关联的用户对象中获取用户名
      if (data['users'] != null) {
        print('🔍 找到users字段: ${data['users']}');
        final userData = data['users'];
        if (userData is Map<String, dynamic> && userData['name'] != null) {
          print('🔍 从users.name获取用户名: ${userData['name']}');
          return userData['name'].toString();
        }
      }
      
      // 从 user 字段获取（备用）
      if (data['user'] != null) {
        print('🔍 找到user字段: ${data['user']}');
        final userData = data['user'];
        if (userData is Map<String, dynamic> && userData['name'] != null) {
          print('🔍 从user.name获取用户名: ${userData['name']}');
          return userData['name'].toString();
        }
      }
      
      // 检查是否有其他可能的用户信息字段
      for (final key in data.keys) {
        if (key.toLowerCase().contains('user') && data[key] is Map<String, dynamic>) {
          final userData = data[key] as Map<String, dynamic>;
          if (userData['name'] != null) {
            print('🔍 从$key.name获取用户名: ${userData['name']}');
            return userData['name'].toString();
          }
        }
      }
      
      print('🔍 未找到用户名，返回null');
      return null;
    }
    
    return TaskHistory(
      id: data['id'] ?? '',
      taskId: data['taskId'] ?? '',
      action: mappedAction,
      description: data['description'] ?? '',
      comment: data['comment'],
      createdAt: parseCreatedAt(),
      userId: data['userId'] ?? data['usersId'] ?? '',
      userName: parseUserName(),
    );
  }

  // 转换为 Manifest API 格式
  Map<String, dynamic> toMap() {
    return {
      'taskId': taskId,
      'action': _mapActionToServer(action),
      'description': description,
      'comment': comment,
      'createdTime': createdAt.toLocal().toIso8601String(),
    };
  }

  // 获取操作显示名称
  String get actionDisplayName {
    switch (action) {
      case TaskHistoryAction.create:
        return '创建任务';
      case TaskHistoryAction.update:
        return '更新任务';
      case TaskHistoryAction.assign:
        return '指派任务';
      case TaskHistoryAction.statusChange:
        return '状态变更';
      case TaskHistoryAction.priorityChange:
        return '优先级变更';
      case TaskHistoryAction.addComment:
        return '添加评论';
      case TaskHistoryAction.delete:
        return '删除任务';
    }
  }

  // 获取操作图标
  String get actionIcon {
    switch (action) {
      case TaskHistoryAction.create:
        return 'Icons.add_circle';
      case TaskHistoryAction.update:
        return 'Icons.edit';
      case TaskHistoryAction.assign:
        return 'Icons.person_add';
      case TaskHistoryAction.statusChange:
        return 'Icons.swap_horiz';
      case TaskHistoryAction.priorityChange:
        return 'Icons.priority_high';
      case TaskHistoryAction.addComment:
        return 'Icons.comment';
      case TaskHistoryAction.delete:
        return 'Icons.delete';
    }
  }

  // 获取操作颜色
  String get actionColorHex {
    switch (action) {
      case TaskHistoryAction.create:
        return '#10B981'; // 绿色
      case TaskHistoryAction.update:
        return '#3B82F6'; // 蓝色
      case TaskHistoryAction.assign:
        return '#8B5CF6'; // 紫色
      case TaskHistoryAction.statusChange:
        return '#F59E0B'; // 橙色
      case TaskHistoryAction.priorityChange:
        return '#EF4444'; // 红色
      case TaskHistoryAction.addComment:
        return '#6B7280'; // 灰色
      case TaskHistoryAction.delete:
        return '#DC2626'; // 深红色
    }
  }

  // 是否有评论内容
  bool get hasComment => comment != null && comment!.isNotEmpty;

  // 是否有变更详情（已移除 oldValues 和 newValues 字段）
  bool get hasChangeDetails => false;
}

// 任务历史操作枚举
enum TaskHistoryAction {
  create,
  update,
  assign,
  statusChange,
  priorityChange,
  addComment,
  delete,
}

// 映射辅助函数
String _mapActionToServer(TaskHistoryAction action) {
  switch (action) {
    case TaskHistoryAction.create:
      return 'create';
    case TaskHistoryAction.update:
      return 'update';
    case TaskHistoryAction.assign:
      return 'assign';
    case TaskHistoryAction.statusChange:
      return 'statusChange';
    case TaskHistoryAction.priorityChange:
      return 'priorityChange';
    case TaskHistoryAction.addComment:
      return 'addComment';
    case TaskHistoryAction.delete:
      return 'delete';
  }
}

TaskHistoryAction _mapActionFromServer(String value) {
  switch (value) {
    case 'create':
      return TaskHistoryAction.create;
    case 'update':
      return TaskHistoryAction.update;
    case 'assign':
      return TaskHistoryAction.assign;
    case 'statusChange':
      return TaskHistoryAction.statusChange;
    case 'priorityChange':
      return TaskHistoryAction.priorityChange;
    case 'addComment':
      return TaskHistoryAction.addComment;
    case 'delete':
      return TaskHistoryAction.delete;
    default:
      return TaskHistoryAction.update;
  }
}
