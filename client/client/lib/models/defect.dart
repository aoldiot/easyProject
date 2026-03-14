import 'dart:convert';

class Defect {
  final String id;
  final String projectsId; // 使用Manifest自动生成的关系字段名
  final String title;
  final String assigneeId;
  final DateTime startTime;
  final DateTime endTime;
  final DefectPriority priority;
  final DefectStatus status;
  final String description;
  final String? parentDefectId;
  final List<String> subtaskIds;
  final int progress; // 0-100
  final String? icon;
  final DefectType type;
  final String remarks; // 备注字段
  final List<DefectAuditLog> auditLogs; // 审计日志
  final List<String> attachments; // 附件列表

  const Defect({
    required this.id,
    required this.projectsId,
    required this.title,
    required this.assigneeId,
    required this.startTime,
    required this.endTime,
    required this.priority,
    this.status = DefectStatus.open,
    this.description = '',
    this.parentDefectId,
    this.subtaskIds = const [],
    this.progress = 0,
    this.icon,
    this.type = DefectType.bug,
    this.remarks = '',
    this.auditLogs = const [],
    this.attachments = const [],
  });

  Defect copyWith({
    String? id,
    String? projectId,
    String? title,
    String? assigneeId,
    DateTime? startTime,
    DateTime? endTime,
    DefectPriority? priority,
    DefectStatus? status,
    String? description,
    String? parentDefectId,
    List<String>? subtaskIds,
    int? progress,
    String? icon,
    DefectType? type,
    String? remarks,
    List<DefectAuditLog>? auditLogs,
    List<String>? attachments,
  }) {
    return Defect(
      id: id ?? this.id,
      projectsId: projectId ?? this.projectsId,
      title: title ?? this.title,
      assigneeId: assigneeId ?? this.assigneeId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      description: description ?? this.description,
      parentDefectId: parentDefectId ?? this.parentDefectId,
      subtaskIds: subtaskIds ?? this.subtaskIds,
      progress: progress ?? this.progress,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      remarks: remarks ?? this.remarks,
      auditLogs: auditLogs ?? this.auditLogs,
      attachments: attachments ?? this.attachments,
    );
  }

  // Create Defect from Appwrite document
  factory Defect.fromDocument(Map<String, dynamic> doc) {
    final String rawStatus = (doc['status'] as String?) ?? 'open';
    final DefectStatus mappedStatus = _mapStatusFromServer(rawStatus);
    final String rawPriority = (doc['priority'] as String?) ?? 'medium';
    final DefectPriority mappedPriority = _mapPriorityFromServer(rawPriority);
    final String rawType = (doc['type'] as String?) ?? 'bug';
    final DefectType mappedType = _mapTypeFromServer(rawType);
    
    // 解析审计日志
    List<DefectAuditLog> auditLogs = [];
    if (doc['auditLogs'] != null) {
      final List<dynamic> logsData = doc['auditLogs'] as List<dynamic>;
      auditLogs = logsData.map((logData) {
        if (logData is String) {
          // 如果是JSON字符串，解析它
          final Map<String, dynamic> logMap = jsonDecode(logData) as Map<String, dynamic>;
          return DefectAuditLog.fromMap(logMap);
        } else if (logData is Map<String, dynamic>) {
          // 如果是Map对象，直接使用
          return DefectAuditLog.fromMap(logData);
        } else {
          // 其他情况，跳过
          return null;
        }
      }).where((log) => log != null).cast<DefectAuditLog>().toList();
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
    
    return Defect(
      id: doc['\$id'] ?? (doc['defectNumber'] ?? ''),
      projectsId: parseProjectsId(doc['projectsId'] ?? doc['projects'] ?? doc['projectId']), // 优先使用关系字段
      title: doc['title'] ?? '',
      assigneeId: doc['assigneeId'] ?? '',
      startTime: DateTime.parse(doc['startDate'] ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(doc['endDate'] ?? DateTime.now().toIso8601String()),
      priority: mappedPriority,
      status: mappedStatus,
      description: doc['description'] ?? '',
      parentDefectId: doc['parentDefectId'],
      subtaskIds: List<String>.from(doc['subtaskIds'] ?? const <String>[]),
      progress: (doc['progress'] is int) ? (doc['progress'] as int) : 0,
      icon: doc['icon'],
      type: mappedType,
      remarks: doc['remarks'] ?? '',
      auditLogs: auditLogs,
      attachments: List<String>.from(doc['attachments'] ?? const <String>[]),
    );
  }

  // Convert Defect to Appwrite document map
  Map<String, dynamic> toDocument({required String tenantId, required String defectNumber}) {
    final data = <String, dynamic>{
      'projectsId': projectsId, // 使用关系字段名
      'defectNumber': defectNumber,
      'title': title,
      'assigneeId': assigneeId,
      'startDate': startTime.toIso8601String(),
      'endDate': endTime.toIso8601String(),
      'priority': _mapPriorityToServer(priority),
      'status': _mapStatusToServer(status),
      'description': description,
      'parentDefectId': parentDefectId,
      'subtaskIds': subtaskIds,
      'progress': progress,
      'type': _mapTypeToServer(type),
      'remarks': remarks,
      'auditLogs': auditLogs.map((log) => jsonEncode(log.toMap())).toList(),
      'attachments': attachments,
      'tenantId': tenantId,
    };
    
    return data;
  }
}

// 缺陷状态枚举
enum DefectStatus {
  open('待处理'),
  inProgress('处理中'),
  resolved('已解决'),
  closed('已关闭'),
  reopened('重新打开');

  const DefectStatus(this.displayName);
  final String displayName;
}

// 缺陷优先级枚举
enum DefectPriority {
  low('低'),
  medium('中'),
  high('高'),
  critical('严重');

  const DefectPriority(this.displayName);
  final String displayName;
}

// 缺陷类型枚举
enum DefectType {
  bug('缺陷'),
  enhancement('改进'),
  feature('功能'),
  task('任务');

  const DefectType(this.displayName);
  final String displayName;
}

// 缺陷状态颜色映射
extension DefectStatusExtension on DefectStatus {
  String get colorHex {
    switch (this) {
      case DefectStatus.open:
        return '#6B7280'; // 灰色
      case DefectStatus.inProgress:
        return '#3B82F6'; // 蓝色
      case DefectStatus.resolved:
        return '#10B981'; // 绿色
      case DefectStatus.closed:
        return '#9CA3AF'; // 浅灰色
      case DefectStatus.reopened:
        return '#F59E0B'; // 橙色
    }
  }
}

// Mapping helpers between client enums and server enum values
String _mapStatusToServer(DefectStatus status) {
  switch (status) {
    case DefectStatus.open:
      return 'open';
    case DefectStatus.inProgress:
      return 'inProgress';
    case DefectStatus.resolved:
      return 'resolved';
    case DefectStatus.closed:
      return 'closed';
    case DefectStatus.reopened:
      return 'reopened';
  }
}

DefectStatus _mapStatusFromServer(String value) {
  switch (value) {
    case 'open':
      return DefectStatus.open;
    case 'inProgress':
      return DefectStatus.inProgress;
    case 'resolved':
      return DefectStatus.resolved;
    case 'closed':
      return DefectStatus.closed;
    case 'reopened':
      return DefectStatus.reopened;
    default:
      return DefectStatus.open;
  }
}

String _mapPriorityToServer(DefectPriority priority) {
  switch (priority) {
    case DefectPriority.low:
      return 'low';
    case DefectPriority.medium:
      return 'medium';
    case DefectPriority.high:
      return 'high';
    case DefectPriority.critical:
      return 'critical';
  }
}

DefectPriority _mapPriorityFromServer(String value) {
  switch (value) {
    case 'low':
      return DefectPriority.low;
    case 'medium':
      return DefectPriority.medium;
    case 'high':
      return DefectPriority.high;
    case 'critical':
      return DefectPriority.critical;
    default:
      return DefectPriority.medium;
  }
}

String _mapTypeToServer(DefectType type) {
  switch (type) {
    case DefectType.bug:
      return 'bug';
    case DefectType.enhancement:
      return 'enhancement';
    case DefectType.feature:
      return 'feature';
    case DefectType.task:
      return 'task';
  }
}

DefectType _mapTypeFromServer(String value) {
  switch (value) {
    case 'bug':
      return DefectType.bug;
    case 'enhancement':
      return DefectType.enhancement;
    case 'feature':
      return DefectType.feature;
    case 'task':
      return DefectType.task;
    default:
      return DefectType.bug;
  }
}

// 缺陷优先级颜色映射
extension DefectPriorityExtension on DefectPriority {
  String get colorHex {
    switch (this) {
      case DefectPriority.low:
        return '#10B981'; // 绿色
      case DefectPriority.medium:
        return '#F59E0B'; // 黄色
      case DefectPriority.high:
        return '#EF4444'; // 红色
      case DefectPriority.critical:
        return '#DC2626'; // 深红色
    }
  }
}

// 缺陷类型颜色映射
extension DefectTypeExtension on DefectType {
  String get colorHex {
    switch (this) {
      case DefectType.bug:
        return '#EF4444'; // 红色
      case DefectType.enhancement:
        return '#3B82F6'; // 蓝色
      case DefectType.feature:
        return '#10B981'; // 绿色
      case DefectType.task:
        return '#6B7280'; // 灰色
    }
  }
}

// 缺陷审计日志类
class DefectAuditLog {
  final String id;
  final String userId;
  final String userName;
  final DefectAuditAction action;
  final String description;
  final DateTime timestamp;
  final Map<String, dynamic>? oldValues;
  final Map<String, dynamic>? newValues;

  const DefectAuditLog({
    required this.id,
    required this.userId,
    required this.userName,
    required this.action,
    required this.description,
    required this.timestamp,
    this.oldValues,
    this.newValues,
  });

  factory DefectAuditLog.fromMap(Map<String, dynamic> map) {
    return DefectAuditLog(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      action: _mapActionFromString(map['action'] ?? 'create'),
      description: map['description'] ?? '',
      timestamp: DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
      oldValues: map['oldValues'] != null ? Map<String, dynamic>.from(map['oldValues']) : null,
      newValues: map['newValues'] != null ? Map<String, dynamic>.from(map['newValues']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'action': _mapActionToString(action),
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'oldValues': oldValues,
      'newValues': newValues,
    };
  }

  DefectAuditLog copyWith({
    String? id,
    String? userId,
    String? userName,
    DefectAuditAction? action,
    String? description,
    DateTime? timestamp,
    Map<String, dynamic>? oldValues,
    Map<String, dynamic>? newValues,
  }) {
    return DefectAuditLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      action: action ?? this.action,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      oldValues: oldValues ?? this.oldValues,
      newValues: newValues ?? this.newValues,
    );
  }
}

// 缺陷审计操作枚举
enum DefectAuditAction {
  create('创建'),
  update('修改'),
  assign('指派'),
  statusChange('状态变更'),
  priorityChange('优先级变更'),
  addRemark('添加备注'),
  delete('删除');

  const DefectAuditAction(this.displayName);
  final String displayName;
}

// 审计操作映射
String _mapActionToString(DefectAuditAction action) {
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

DefectAuditAction _mapActionFromString(String value) {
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
      return DefectAuditAction.create;
  }
}
