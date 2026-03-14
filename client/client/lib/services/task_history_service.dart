import 'dart:convert';
import '../models/task_history.dart';
import 'manifest_service.dart';

class TaskHistoryService {
  final ManifestService _manifestService;

  TaskHistoryService(this._manifestService);

  /// 获取任务的历史记录列表
  Future<List<TaskHistory>> getTaskHistories(String taskId) async {
    try {
      final response = await _manifestService.getDocuments('task-histories', 
        queryParams: {
          'taskId_eq': taskId, // 使用属性字段名
          'orderBy': 'createdTime', // 排序字段
          'order': 'ASC', // 排序方向
          'relations': 'users', // 关联查询用户信息
        }
      );

      final List<TaskHistory> histories = [];
      print('🔍 API响应: $response');
      
      if (response['data'] != null) {
        print('🔍 找到data字段，包含 ${response['data'].length} 条记录');
        for (final doc in response['data']) {
          print('🔍 解析文档: $doc');
          final history = TaskHistory.fromMap(doc);
          
          // 动态解析描述中的用户ID
          if (history.description.contains(RegExp(r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', caseSensitive: false))) {
            print('🔍 发现描述中包含用户ID，正在解析: ${history.description}');
            final parsedDescription = await _parseDescriptionWithUserNames(history.description);
            final updatedHistory = history.copyWith(description: parsedDescription);
            histories.add(updatedHistory);
          } else {
            histories.add(history);
          }
        }
      } else if (response['documents'] != null) {
        print('🔍 找到documents字段，包含 ${response['documents'].length} 条记录');
        for (final doc in response['documents']) {
          print('🔍 解析文档: $doc');
          final history = TaskHistory.fromMap(doc);
          
          // 动态解析描述中的用户ID
          if (history.description.contains(RegExp(r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', caseSensitive: false))) {
            print('🔍 发现描述中包含用户ID，正在解析: ${history.description}');
            final parsedDescription = await _parseDescriptionWithUserNames(history.description);
            final updatedHistory = history.copyWith(description: parsedDescription);
            histories.add(updatedHistory);
          } else {
            histories.add(history);
          }
        }
      } else {
        print('🔍 未找到data或documents字段');
      }

      print('🔍 最终解析出 ${histories.length} 条历史记录');
      return histories;
    } catch (e) {
      print('获取任务历史记录失败: $e');
      rethrow;
    }
  }

  /// 添加任务历史记录
  Future<TaskHistory> addTaskHistory({
    required String taskId,
    required TaskHistoryAction action,
    required String description,
    String? comment,
    String? userId,
  }) async {
    try {
      final historyData = {
        'taskId': taskId,
        'tasksId': taskId,  // 关系字段
        'action': _mapActionToServer(action),
        'description': description,
        'comment': comment,
        'createdTime': DateTime.now().toLocal().toIso8601String(),
      };

      // 如果提供了用户ID，添加到数据中并获取用户名
      if (userId != null) {
        historyData['usersId'] = userId;
        try {
          final userData = await _manifestService.getUser(userId);
          historyData['userName'] = userData['name'] ?? userId;
        } catch (e) {
          print('获取用户名失败: $e');
          historyData['userName'] = userId; // 获取失败时使用用户ID
        }
      }

      final response = await _manifestService.createDocument('task-histories', historyData);

      return TaskHistory.fromMap(response);
    } catch (e) {
      print('添加任务历史记录失败: $e');
      rethrow;
    }
  }

  /// 添加评论
  Future<TaskHistory> addComment({
    required String taskId,
    required String comment,
    String? userId,
  }) async {
    return addTaskHistory(
      taskId: taskId,
      action: TaskHistoryAction.addComment,
      description: '添加了评论',
      comment: comment,
      userId: userId,
    );
  }

  /// 记录任务状态变更
  Future<TaskHistory> recordStatusChange({
    required String taskId,
    required String oldStatus,
    required String newStatus,
    String? userId,
  }) async {
    return addTaskHistory(
      taskId: taskId,
      action: TaskHistoryAction.statusChange,
      description: '状态从 $oldStatus 变更为 $newStatus',
      userId: userId,
    );
  }

  /// 记录任务优先级变更
  Future<TaskHistory> recordPriorityChange({
    required String taskId,
    required String oldPriority,
    required String newPriority,
    String? userId,
  }) async {
    return addTaskHistory(
      taskId: taskId,
      action: TaskHistoryAction.priorityChange,
      description: '优先级从 $oldPriority 变更为 $newPriority',
      userId: userId,
    );
  }

  /// 记录任务指派
  Future<TaskHistory> recordAssign({
    required String taskId,
    required String oldAssignee,
    required String newAssignee,
    String? userId,
  }) async {
    print('🔍 recordAssign called with oldAssignee: $oldAssignee, newAssignee: $newAssignee');
    
    // 获取用户名而不是使用ID
    String oldAssigneeName = await _getUserName(oldAssignee);
    String newAssigneeName = await _getUserName(newAssignee);
    
    print('🔍 获取到的用户名 - oldAssigneeName: $oldAssigneeName, newAssigneeName: $newAssigneeName');
    
    return addTaskHistory(
      taskId: taskId,
      action: TaskHistoryAction.assign,
      description: '从 $oldAssigneeName 指派给 $newAssigneeName',
      userId: userId,
    );
  }

  /// 记录任务创建
  Future<TaskHistory> recordCreate({
    required String taskId,
    required String taskTitle,
    String? userId,
  }) async {
    return addTaskHistory(
      taskId: taskId,
      action: TaskHistoryAction.create,
      description: '创建了任务 "$taskTitle"',
      userId: userId,
    );
  }

  /// 记录任务更新
  Future<TaskHistory> recordUpdate({
    required String taskId,
    required String description,
    String? userId,
  }) async {
    return addTaskHistory(
      taskId: taskId,
      action: TaskHistoryAction.update,
      description: description,
      userId: userId,
    );
  }

  /// 记录任务删除
  Future<TaskHistory> recordDelete({
    required String taskId,
    required String taskTitle,
    String? userId,
  }) async {
    return addTaskHistory(
      taskId: taskId,
      action: TaskHistoryAction.delete,
      description: '删除了任务 "$taskTitle"',
      userId: userId,
    );
  }

  /// 动态解析历史记录描述中的用户ID为用户名
  Future<String> _parseDescriptionWithUserNames(String description) async {
    // 检查描述中是否包含用户ID模式（UUID格式）
    final RegExp userIdPattern = RegExp(r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', caseSensitive: false);
    
    String result = description;
    final matches = userIdPattern.allMatches(description);
    
    for (final match in matches) {
      final userId = match.group(0)!;
      final userName = await _getUserName(userId);
      result = result.replaceAll(userId, userName);
    }
    
    return result;
  }

  /// 获取用户名
  Future<String> _getUserName(String userId) async {
    print('🔍 _getUserName called with userId: $userId');
    
    if (userId.isEmpty) {
      print('🔍 userId为空，返回"未分配"');
      return '未分配';
    }
    
    try {
      print('🔍 正在获取用户信息: $userId');
      final userData = await _manifestService.getUser(userId);
      print('🔍 获取到用户数据: $userData');
      final userName = userData['name'] ?? userId;
      print('🔍 返回用户名: $userName');
      return userName; // 如果获取不到用户名，返回用户ID
    } catch (e) {
      print('🔍 获取用户名失败: $e');
      return userId; // 获取失败时返回用户ID
    }
  }

  /// 映射操作到服务器格式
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
}
