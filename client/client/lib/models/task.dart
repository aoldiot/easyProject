class Task {
  final String id;
  final String projectsId; // 使用Manifest自动生成的关系字段名
  final String title;
  final TaskType taskType; // task 或 bug
  final String assignee;
  final DateTime startTime;
  final DateTime endTime;
  final TaskPriority priority;
  final TaskStatus status;
  final String description;
  final String? parentTaskId;
  final List<String> subtaskIds;
  final int progress; // 0-100
  final String? icon;
  final List<String> attachments; // 附件列表
  final List<DefectAuditLog> auditLogs; // 审计日志
  final String? assigneeId; // 兼容性字段

  const Task({
    required this.id,
    required this.projectsId,
    required this.title,
    this.taskType = TaskType.task,
    required this.assignee,
    required this.startTime,
    required this.endTime,
    required this.priority,
    this.status = TaskStatus.todo,
    this.description = '',
    this.parentTaskId,
    this.subtaskIds = const [],
    this.progress = 0,
    this.icon,
    this.attachments = const [],
    this.auditLogs = const [],
    this.assigneeId,
  });

  Task copyWith({
    String? id,
    String? projectsId,
    String? title,
    TaskType? taskType,
    String? assignee,
    DateTime? startTime,
    DateTime? endTime,
    TaskPriority? priority,
    TaskStatus? status,
    String? description,
    String? parentTaskId,
    List<String>? subtaskIds,
    int? progress,
    String? icon,
    List<String>? attachments,
    List<DefectAuditLog>? auditLogs,
    String? assigneeId,
  }) {
    return Task(
      id: id ?? this.id,
      projectsId: projectsId ?? this.projectsId,
      title: title ?? this.title,
      taskType: taskType ?? this.taskType,
      assignee: assignee ?? this.assignee,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      description: description ?? this.description,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      subtaskIds: subtaskIds ?? this.subtaskIds,
      progress: progress ?? this.progress,
      icon: icon ?? this.icon,
      attachments: attachments ?? this.attachments,
      auditLogs: auditLogs ?? this.auditLogs,
      assigneeId: assigneeId ?? this.assigneeId,
    );
  }

  // Create Task from Appwrite document (已废弃，使用 Manifest)
  factory Task.fromDocument(Map<String, dynamic> doc) {
    final String rawStatus = (doc['status'] as String?) ?? 'todo';
    final TaskStatus mappedStatus = _mapStatusFromServer(rawStatus);
    final String rawPriority = (doc['priority'] as String?) ?? 'medium';
    final TaskPriority mappedPriority = _mapPriorityFromServer(rawPriority);
    final String rawTaskType = (doc['taskType'] as String?) ?? 'task';
    final TaskType mappedTaskType = _mapTaskTypeFromServer(rawTaskType);
    return Task(
      id: doc['\$id'] ?? (doc['taskNumber'] ?? ''),
      projectsId: doc['projectsId'] ?? doc['projectId'] ?? '', // 优先使用关系字段，兼容旧字段
      title: doc['title'] ?? '',
      taskType: mappedTaskType,
      assignee: doc['assigneeId'] ?? '',
      startTime: DateTime.parse(doc['startDate'] ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(doc['endDate'] ?? DateTime.now().toIso8601String()),
      priority: mappedPriority,
      status: mappedStatus,
      description: doc['description'] ?? '',
      parentTaskId: doc['parentTaskId'],
      subtaskIds: List<String>.from(doc['subtaskIds'] ?? const <String>[]),
      progress: (doc['progress'] is int) ? (doc['progress'] as int) : 0,
      icon: doc['icon'],
      attachments: List<String>.from(doc['attachments'] ?? const <String>[]),
    );
  }

  // Create Task from Manifest API response
  factory Task.fromMap(Map<String, dynamic> data) {
    print('🔍 Parsing task from map: ${data['id']} - ${data['title']}');
    print('  📋 Task assignee: ${data['assignee']}');
    
    final String rawStatus = (data['status'] as String?) ?? 'todo';
    final TaskStatus mappedStatus = _mapStatusFromServer(rawStatus);
    
    final String rawPriority = (data['priority'] as String?) ?? 'medium';
    final TaskPriority mappedPriority = _mapPriorityFromServer(rawPriority);
    
    final String rawTaskType = (data['taskType'] as String?) ?? 'task';
    final TaskType mappedTaskType = _mapTaskTypeFromServer(rawTaskType);
    
    // 解析日期，支持 "YYYY-MM-DD" 格式
    DateTime parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) {
        return DateTime.now();
      }
      // 如果是 "YYYY-MM-DD" 格式，添加时间部分
      if (!dateStr.contains('T')) {
        dateStr = '${dateStr}T00:00:00.000Z';
      }
      return DateTime.parse(dateStr);
    }
    
    // 解析 subtaskIds
    List<String> parseSubtaskIds(dynamic value) {
      if (value == null) return [];
      if (value is String) {
        return value.split(',').where((s) => s.isNotEmpty).toList();
      }
      if (value is List) {
        return value.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
      }
      return [];
    }
    
    // 解析 attachments
    List<String> parseAttachments(dynamic value) {
      if (value == null) return [];
      if (value is String) {
        return value.split(',').where((s) => s.isNotEmpty).toList();
      }
      if (value is List) {
        return value.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
      }
      return [];
    }
    
    // 解析 assignee 字段，处理可能的对象类型
    String parseAssignee(dynamic assigneeValue) {
      if (assigneeValue == null) return '';
      if (assigneeValue is String) return assigneeValue;
      if (assigneeValue is Map<String, dynamic>) {
        // 如果是对象，尝试获取 id 或 name 字段
        return assigneeValue['id']?.toString() ?? assigneeValue['name']?.toString() ?? '';
      }
      return assigneeValue.toString();
    }
    
    // 解析 projectsId 字段，处理可能的对象类型
    String parseProjectsId(dynamic projectsValue) {
      if (projectsValue == null) return '';
      if (projectsValue is String) return projectsValue;
      if (projectsValue is Map<String, dynamic>) {
        // 如果是项目对象，获取其 id 字段
        return projectsValue['id']?.toString() ?? '';
      }
      return projectsValue.toString();
    }
    
    return Task(
      id: data['id'] ?? '',
      projectsId: parseProjectsId(data['projectsId'] ?? data['projects'] ?? data['projectId']), // 优先使用关系字段
      title: data['title'] ?? '',
      taskType: mappedTaskType,
      assignee: parseAssignee(data['assignee']),
      startTime: parseDate(data['startTime']),
      endTime: parseDate(data['endTime']),
      priority: mappedPriority,
      status: mappedStatus,
      description: data['description'] ?? '',
      parentTaskId: data['parentTaskId'],
      subtaskIds: parseSubtaskIds(data['subtaskIds']),
      progress: (data['progress'] is int) ? (data['progress'] as int) : ((data['progress'] is double) ? (data['progress'] as double).toInt() : 0),
      icon: data['icon'],
      attachments: parseAttachments(data['attachments']),
      auditLogs: [], // 暂时为空，后续可以从API获取
      assigneeId: parseAssignee(data['assignee']), // 使用相同的解析逻辑
    );
  }

  // Convert Task to Appwrite document map
  Map<String, dynamic> toDocument({required String tenantId, required String taskNumber}) {
    final data = <String, dynamic>{
      'projectsId': projectsId, // 使用关系字段名
      'taskNumber': taskNumber,
      'title': title,
      'assigneeId': assignee,
      'startDate': startTime.toIso8601String(),
      'endDate': endTime.toIso8601String(),
      'priority': _mapPriorityToServer(priority),
      'status': _mapStatusToServer(status),
      'description': description,
      'parentTaskId': parentTaskId,
      'subtaskIds': subtaskIds,
      'progress': progress,
      'attachments': attachments,
      'tenantId': tenantId,
    };
    
    return data;
  }

  // Convert Task to Manifest API format
  Map<String, dynamic> toMap({String? creatorId}) {
    final data = {
      'projectsId': projectsId, // 使用关系字段名
      'title': title,
      'taskType': _mapTaskTypeToServer(taskType),
      'assignee': assignee,
      'startTime': startTime.toIso8601String().split('T')[0], // 只发送日期部分
      'endTime': endTime.toIso8601String().split('T')[0], // 只发送日期部分
      'priority': _mapPriorityToServer(priority),
      'status': _mapStatusToServer(status),
      'description': description,
      'parentTaskId': parentTaskId,
      'subtaskIds': subtaskIds.join(','),
      'progress': progress,
      'icon': icon,
      'attachments': attachments.join(','),
    };
    
    // 如果提供了创建者ID，添加到数据中
    if (creatorId != null && creatorId.isNotEmpty) {
      data['usersId'] = creatorId;
    }
    
    return data;
  }
}

// 任务类型枚举
enum TaskType {
  task('任务'),
  bug('缺陷');

  const TaskType(this.displayName);
  final String displayName;
}

// 任务类型颜色映射
extension TaskTypeExtension on TaskType {
  String get colorHex {
    switch (this) {
      case TaskType.task:
        return '#3B82F6'; // 蓝色
      case TaskType.bug:
        return '#EF4444'; // 红色
    }
  }
}

// 任务状态枚举
enum TaskStatus {
  todo('待办'),
  inProgress('进行中'),
  completed('已完成'),
  blocked('阻塞'),
  cancelled('已取消'),
  closed('已关闭');

  const TaskStatus(this.displayName);
  final String displayName;
}

// 任务优先级枚举
enum TaskPriority {
  low('低'),
  medium('中'),
  high('高'),
  urgent('紧急');

  const TaskPriority(this.displayName);
  final String displayName;
}

// 任务状态颜色映射
extension TaskStatusExtension on TaskStatus {
  String get colorHex {
    switch (this) {
      case TaskStatus.todo:
        return '#6B7280'; // 灰色
      case TaskStatus.inProgress:
        return '#3B82F6'; // 蓝色
      case TaskStatus.completed:
        return '#10B981'; // 绿色
      case TaskStatus.blocked:
        return '#EF4444'; // 红色
      case TaskStatus.cancelled:
        return '#9CA3AF'; // 浅灰色
      case TaskStatus.closed:
        return '#6B7280'; // 深灰色
    }
  }
}

// Mapping helpers between client enums and server enum values
String _mapStatusToServer(TaskStatus status) {
  switch (status) {
    case TaskStatus.todo:
      return 'todo';
    case TaskStatus.inProgress:
      return 'inProgress';
    case TaskStatus.completed:
      return 'done';
    case TaskStatus.blocked:
      return 'blocked';
    case TaskStatus.cancelled:
      return 'cancelled';
    case TaskStatus.closed:
      return 'closed';
  }
}

TaskStatus _mapStatusFromServer(String value) {
  switch (value) {
    case 'todo':
      return TaskStatus.todo;
    case 'inProgress':
      return TaskStatus.inProgress;
    case 'done':
      return TaskStatus.completed;
    case 'blocked':
      return TaskStatus.blocked;
    case 'cancelled':
      return TaskStatus.cancelled;
    case 'closed':
      return TaskStatus.closed;
    default:
      return TaskStatus.todo;
  }
}

String _mapPriorityToServer(TaskPriority priority) {
  switch (priority) {
    case TaskPriority.low:
      return 'low';
    case TaskPriority.medium:
      return 'medium';
    case TaskPriority.high:
      return 'high';
    case TaskPriority.urgent:
      return 'urgent';
  }
}

TaskPriority _mapPriorityFromServer(String value) {
  switch (value) {
    case 'low':
      return TaskPriority.low;
    case 'medium':
      return TaskPriority.medium;
    case 'high':
      return TaskPriority.high;
    case 'urgent':
      return TaskPriority.urgent;
    default:
      return TaskPriority.medium;
  }
}

String _mapTaskTypeToServer(TaskType taskType) {
  switch (taskType) {
    case TaskType.task:
      return 'task';
    case TaskType.bug:
      return 'bug';
  }
}

TaskType _mapTaskTypeFromServer(String value) {
  switch (value) {
    case 'task':
      return TaskType.task;
    case 'bug':
      return TaskType.bug;
    default:
      return TaskType.task;
  }
}

// 任务优先级颜色映射
extension TaskPriorityExtension on TaskPriority {
  String get colorHex {
    switch (this) {
      case TaskPriority.low:
        return '#10B981'; // 绿色
      case TaskPriority.medium:
        return '#F59E0B'; // 黄色
      case TaskPriority.high:
        return '#EF4444'; // 红色
      case TaskPriority.urgent:
        return '#DC2626'; // 深红色
    }
  }
}

// 缺陷审计日志
class DefectAuditLog {
  final String id;
  final String defectId;
  final DefectAuditAction action;
  final String userId;
  final String userName;
  final String description;
  final DateTime timestamp;
  final Map<String, dynamic>? oldValues;
  final Map<String, dynamic>? newValues;

  const DefectAuditLog({
    required this.id,
    required this.defectId,
    required this.action,
    required this.userId,
    required this.userName,
    required this.description,
    required this.timestamp,
    this.oldValues,
    this.newValues,
  });

  factory DefectAuditLog.fromMap(Map<String, dynamic> data) {
    return DefectAuditLog(
      id: data['id'] ?? '',
      defectId: data['defectId'] ?? '',
      action: _mapAuditActionFromString(data['action'] ?? ''),
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      description: data['description'] ?? '',
      timestamp: DateTime.parse(data['timestamp'] ?? DateTime.now().toIso8601String()),
      oldValues: data['oldValues'],
      newValues: data['newValues'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'defectId': defectId,
      'action': _mapAuditActionToString(action),
      'userId': userId,
      'userName': userName,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'oldValues': oldValues,
      'newValues': newValues,
    };
  }

  static DefectAuditAction _mapAuditActionFromString(String value) {
    switch (value) {
      case 'create':
        return DefectAuditAction.create;
      case 'update':
        return DefectAuditAction.update;
      case 'assign':
        return DefectAuditAction.assign;
      case 'statusChange':
        return DefectAuditAction.statusChange;
      case 'priorityChange':
        return DefectAuditAction.priorityChange;
      case 'addRemark':
        return DefectAuditAction.addRemark;
      case 'delete':
        return DefectAuditAction.delete;
      default:
        return DefectAuditAction.update;
    }
  }

  static String _mapAuditActionToString(DefectAuditAction action) {
    switch (action) {
      case DefectAuditAction.create:
        return 'create';
      case DefectAuditAction.update:
        return 'update';
      case DefectAuditAction.assign:
        return 'assign';
      case DefectAuditAction.statusChange:
        return 'statusChange';
      case DefectAuditAction.priorityChange:
        return 'priorityChange';
      case DefectAuditAction.addRemark:
        return 'addRemark';
      case DefectAuditAction.delete:
        return 'delete';
    }
  }
}

// 缺陷审计操作枚举
enum DefectAuditAction {
  create,
  update,
  assign,
  statusChange,
  priorityChange,
  addRemark,
  delete,
}
