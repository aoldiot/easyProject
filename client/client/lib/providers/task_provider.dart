import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../services/manifest_service.dart';
import '../utils/error_handler.dart';
import 'auth_provider.dart';
import 'task_history_provider.dart';

// 当前选中的项目ID
final selectedProjectIdProvider = StateProvider<String?>((ref) => null);

// 当前视图模式（任务列表或甘特图）
final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.taskList);

// 列宽状态提供者
final columnWidthsProvider = StateProvider<List<double>>((ref) => [
  50.0,  // 编号列
  250.0, // 标题列（增加宽度以容纳状态和优先级标签）
  100.0, // 负责人列
  90.0, // 开始时间列
  90.0, // 结束时间列
]);

// 任务列表状态管理（从 Manifest 加载）
class TaskNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  TaskNotifier(this._manifestService) : super(const AsyncValue.data(<Task>[]));

  final ManifestService _manifestService;

  Future<void> loadForProject(String projectId) async {
    try {
      print('📡 TaskNotifier.loadForProject called for projectId: $projectId');
      state = const AsyncValue.loading();
      
      final tasks = await _manifestService.getTasksByProject(projectId);
      print('✅ Received tasks response: ${tasks.length} tasks');
      
      print('✅ Parsed ${tasks.length} tasks');
      state = AsyncValue.data(tasks);
    } catch (e, st) {
      print('❌ Error loading tasks: $e');
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createTask({required Task task, required String tenantId, required String taskNumber}) async {
    try {
      // 不设置 loading 状态，避免 UI 闪烁
      print('📝 Creating task for project: ${task.projectsId}');
      
      // 创建任务
      final response = await _manifestService.createTask(task.toMap(creatorId: tenantId));
      print('✅ Task created successfully: ${response.id}');
      
      // 重新加载项目任务
      await loadForProject(task.projectsId);
    } catch (e, st) {
      print('❌ Create task failed: $e');
      // 如果是权限不足错误，不要将状态设置为error，保持当前数据
      if (ErrorHandler.isPermissionError(e)) {
        // 重新加载项目任务以保持数据状态
        await loadForProject(task.projectsId);
        rethrow; // 重新抛出错误，让调用者处理权限提示
      } else {
        // 其他错误才设置为error状态
        state = AsyncValue.error(e, st);
        rethrow;
      }
    }
  }

  Future<void> updateTask({required String taskId, required Map<String, dynamic> data, required String projectId, WidgetRef? ref}) async {
    try {
      state = const AsyncValue.loading();
      
      await _manifestService.updateTask(taskId, data);
      await loadForProject(projectId);
      
      // 记录历史
      if (ref != null) {
        try {
          // 获取当前用户ID
          final currentUser = ref.read(currentUserProvider);
          final userId = currentUser?['id'] as String?;
          
          // 生成更新描述
          final updatedFields = data.keys.toList();
          final description = '更新了字段: ${updatedFields.join(', ')}';
          
          await ref.read(taskHistoryProvider(taskId).notifier).recordUpdate(
            taskId: taskId,
            description: description,
            userId: userId,
          );
        } catch (e) {
          print('记录历史失败: $e');
        }
      }
    } catch (e, st) {
      // 如果是权限不足错误，不要将状态设置为error，保持当前数据
      if (ErrorHandler.isPermissionError(e)) {
        // 重新加载项目任务以保持数据状态
        await loadForProject(projectId);
        rethrow; // 重新抛出错误，让调用者处理权限提示
      } else {
        // 其他错误才设置为error状态
        state = AsyncValue.error(e, st);
        rethrow;
      }
    }
  }

  Future<void> deleteTask({required String taskId, required String projectId, WidgetRef? ref}) async {
    try {
      state = const AsyncValue.loading();
      
      // 获取任务信息用于历史记录
      String? taskTitle;
      if (ref != null) {
        final currentTasks = state.valueOrNull ?? [];
        final currentTask = currentTasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('Task not found'));
        taskTitle = currentTask.title;
      }
      
      await _manifestService.deleteTask(taskId);
      await loadForProject(projectId);
      
      // 记录历史
      if (ref != null && taskTitle != null) {
        try {
          // 获取当前用户ID
          final currentUser = ref.read(currentUserProvider);
          final userId = currentUser?['id'] as String?;
          
          await ref.read(taskHistoryProvider(taskId).notifier).recordDelete(
            taskId: taskId,
            taskTitle: taskTitle,
            userId: userId,
          );
        } catch (e) {
          print('记录历史失败: $e');
        }
      }
    } catch (e, st) {
      // 如果是权限不足错误，不要将状态设置为error，保持当前数据
      if (ErrorHandler.isPermissionError(e)) {
        // 重新加载项目任务以保持数据状态
        await loadForProject(projectId);
        rethrow; // 重新抛出错误，让调用者处理权限提示
      } else {
        // 其他错误才设置为error状态
        state = AsyncValue.error(e, st);
        rethrow;
      }
    }
  }
}

final taskListProvider = StateNotifierProvider<TaskNotifier, AsyncValue<List<Task>>>((ref) {
  return TaskNotifier(ManifestService());
});

// 当前项目的任务列表
final projectTasksProvider = Provider<List<Task>>((ref) {
  final projectId = ref.watch(selectedProjectIdProvider);
  final tasksAsync = ref.watch(taskListProvider);
  if (projectId == null) return <Task>[];
  return tasksAsync.when(
    data: (tasks) => tasks.where((t) => t.projectsId == projectId).toList(),
    loading: () => <Task>[],
    error: (_, __) => <Task>[],
  );
});

// 任务搜索关键词
final taskSearchKeywordProvider = StateProvider<String>((ref) => '');

// 任务筛选条件
final taskFilterStatusProvider = StateProvider<TaskStatus?>((ref) => null);
final taskFilterPriorityProvider = StateProvider<TaskPriority?>((ref) => null);
final taskFilterAssigneeProvider = StateProvider<String?>((ref) => null);

// 筛选后的任务列表
final filteredTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(projectTasksProvider);
  final searchKeyword = ref.watch(taskSearchKeywordProvider);
  final status = ref.watch(taskFilterStatusProvider);
  final priority = ref.watch(taskFilterPriorityProvider);
  final assignee = ref.watch(taskFilterAssigneeProvider);

  List<Task> filteredTasks = tasks;

  // 根据搜索关键词筛选
  if (searchKeyword.isNotEmpty) {
    filteredTasks = filteredTasks.where((task) =>
        task.title.toLowerCase().contains(searchKeyword.toLowerCase()) ||
        task.description.toLowerCase().contains(searchKeyword.toLowerCase()) ||
        task.assignee.toLowerCase().contains(searchKeyword.toLowerCase())
    ).toList();
  }

  // 根据状态筛选
  if (status != null) {
    filteredTasks = filteredTasks.where((task) => task.status == status).toList();
  }

  // 根据优先级筛选
  if (priority != null) {
    filteredTasks = filteredTasks.where((task) => task.priority == priority).toList();
  }

  // 根据负责人筛选
  if (assignee != null && assignee.isNotEmpty) {
    filteredTasks = filteredTasks.where((task) => task.assignee == assignee).toList();
  }

  return filteredTasks;
});

// 视图模式枚举
enum ViewMode {
  taskList('任务列表'),
  gantt('甘特图');

  const ViewMode(this.displayName);
  final String displayName;
}

// 任务折叠状态管理
final taskCollapseStateProvider = StateProvider<Map<String, bool>>((ref) => {});

// 层级任务数据模型
class HierarchicalTask {
  final Task task;
  final List<HierarchicalTask> children;
  final int level; // 层级深度，0为顶级任务
  final String hierarchicalNumber; // 多级编号，如 "1", "1.1", "1.1.1"

  const HierarchicalTask({
    required this.task,
    required this.children,
    required this.level,
    required this.hierarchicalNumber,
  });

  // 判断是否有子任务
  bool get hasChildren => children.isNotEmpty;
}

// 构建层级任务结构（使用 parentTaskId 字段）
List<HierarchicalTask> buildTaskHierarchy(List<Task> tasks) {
  print('🔨 Building task hierarchy for ${tasks.length} tasks');
  
  final Map<String, Task> taskMap = {for (var task in tasks) task.id: task};
  final List<HierarchicalTask> result = [];
  final Set<String> processed = {};

  // 根据 parentTaskId 构建父子关系映射
  final Map<String, List<Task>> childrenMap = {};
  for (final task in tasks) {
    final parentId = task.parentTaskId;
    if (parentId != null && parentId.isNotEmpty) {
      childrenMap.putIfAbsent(parentId, () => []).add(task);
      print('  📎 Task "${task.title}" (${task.id}) is child of $parentId');
    } else {
      print('  📌 Task "${task.title}" (${task.id}) is top-level');
    }
  }

  // 递归构建子任务
  List<HierarchicalTask> buildChildren(Task parent, int level, String parentNumber) {
    final List<HierarchicalTask> children = [];
    final childTasks = childrenMap[parent.id] ?? [];
    
    int childIndex = 1;
    for (final childTask in childTasks) {
      if (!processed.contains(childTask.id)) {
        processed.add(childTask.id);
        final childNumber = '$parentNumber.$childIndex';
        final grandChildren = buildChildren(childTask, level + 1, childNumber);
        children.add(HierarchicalTask(
          task: childTask,
          children: grandChildren,
          level: level,
          hierarchicalNumber: childNumber,
        ));
        childIndex++;
      }
    }
    return children;
  }

  // 找到所有顶级任务（没有父任务或父任务不存在的任务）
  int topLevelIndex = 1;
  for (final task in tasks) {
    final isTopLevel = task.parentTaskId == null || 
                      task.parentTaskId!.isEmpty || 
                      !taskMap.containsKey(task.parentTaskId);
    
    if (isTopLevel && !processed.contains(task.id)) {
      processed.add(task.id);
      final topLevelNumber = topLevelIndex.toString();
      final children = buildChildren(task, 1, topLevelNumber);
      
      print('  ✅ Top-level task "${task.title}" has ${children.length} children');
      
      result.add(HierarchicalTask(
        task: task,
        children: children,
        level: 0,
        hierarchicalNumber: topLevelNumber,
      ));
      topLevelIndex++;
    }
  }

  print('🔨 Built hierarchy: ${result.length} top-level tasks');
  return result;
}

// 层级任务提供者
final hierarchicalTasksProvider = Provider<List<HierarchicalTask>>((ref) {
  final tasks = ref.watch(filteredTasksProvider);
  final hierarchy = buildTaskHierarchy(tasks);
  return hierarchy;
});

// 扁平化层级任务（用于显示，考虑折叠状态）
final flattenedTasksProvider = Provider<List<HierarchicalTask>>((ref) {
  final hierarchicalTasks = ref.watch(hierarchicalTasksProvider);
  final collapseState = ref.watch(taskCollapseStateProvider);

  List<HierarchicalTask> flatten(List<HierarchicalTask> tasks, {int depth = 0}) {
    final List<HierarchicalTask> result = [];
    
    for (final hierarchicalTask in tasks) {
      result.add(hierarchicalTask);
      print('  ${'  ' * depth}📄 Level ${hierarchicalTask.level}: ${hierarchicalTask.hierarchicalNumber} - ${hierarchicalTask.task.title}');
      
      // 如果任务没有折叠，则添加其子任务
      final isCollapsed = collapseState[hierarchicalTask.task.id] ?? false;
      if (!isCollapsed && hierarchicalTask.hasChildren) {
        print('  ${'  ' * depth}  ↳ Expanding ${hierarchicalTask.children.length} children');
        result.addAll(flatten(hierarchicalTask.children, depth: depth + 1));
      } else if (isCollapsed && hierarchicalTask.hasChildren) {
        print('  ${'  ' * depth}  ⊟ Collapsed (${hierarchicalTask.children.length} children hidden)');
      }
    }
    
    return result;
  }

  print('📋 Flattening ${hierarchicalTasks.length} hierarchical tasks');
  final flattened = flatten(hierarchicalTasks);
  print('📋 Result: ${flattened.length} flattened tasks');
  
  return flattened;
});

// 移除模拟数据，转为从后端加载

// 项目成员数据模型
class ProjectMember {
  final String id;
  final String name;
  final String? email;
  final String? avatar;
  final bool isLead;

  const ProjectMember({
    required this.id,
    required this.name,
    this.email,
    this.avatar,
    this.isLead = false,
  });
}

// 项目成员提供者
final projectMembersProvider = FutureProvider.family<List<ProjectMember>, String>((ref, projectId) async {
  final manifestService = ManifestService();
  final authState = ref.watch(authProvider);
  
  try {
    // 获取项目详情
    final project = await manifestService.getProject(projectId);
    
    List<ProjectMember> members = [];
    
    // 添加项目负责人
    final projectLead = project['projectLead'] as String?;
    if (projectLead != null && projectLead.isNotEmpty) {
      // 尝试从用户接口获取用户信息
      try {
        final userData = await manifestService.getUser(projectLead);
        members.add(ProjectMember(
          id: projectLead,
          name: userData['name'] ?? projectLead,
          email: userData['email'],
          isLead: true,
        ));
      } catch (e) {
        print('⚠️ Failed to get user info for $projectLead: $e');
        members.add(ProjectMember(
          id: projectLead,
          name: projectLead,
          isLead: true,
        ));
      }
    }
    
    // 添加项目成员
    final membersStr = project['members'] as String? ?? '';
    if (membersStr.isNotEmpty) {
      final memberIds = membersStr.split(',').where((id) => id.isNotEmpty).toList();
      for (final memberId in memberIds) {
        if (memberId == projectLead) continue; // 避免重复添加负责人
        
        try {
          final userData = await manifestService.getUser(memberId);
          members.add(ProjectMember(
            id: memberId,
            name: userData['name'] ?? memberId,
            email: userData['email'],
            isLead: false,
          ));
        } catch (e) {
          print('⚠️ Failed to get user info for $memberId: $e');
          members.add(ProjectMember(
            id: memberId,
            name: memberId,
            isLead: false,
          ));
        }
      }
    }
    
    // 如果当前用户不在成员列表中，添加当前用户
    if (authState.user != null && authState.user!['id'] != null) {
      final currentUserId = authState.user!['id'] as String;
      final isAlreadyAdded = members.any((m) => m.id == currentUserId);
      if (!isAlreadyAdded) {
        members.add(ProjectMember(
          id: currentUserId,
          name: authState.user!['name'] as String? ?? '未知用户',
          email: authState.user!['email'],
          isLead: false,
        ));
      }
    }
    
    // 去重：确保每个用户 ID 只出现一次
    final uniqueMembers = <String, ProjectMember>{};
    for (final member in members) {
      if (!uniqueMembers.containsKey(member.id)) {
        uniqueMembers[member.id] = member;
      } else {
        // 如果已存在，保留更完整的信息（有 email 的优先）
        final existing = uniqueMembers[member.id]!;
        if (member.email != null && existing.email == null) {
          uniqueMembers[member.id] = member;
        }
      }
    }
    
    print('✅ Loaded ${uniqueMembers.length} unique project members');
    return uniqueMembers.values.toList();
  } catch (e) {
    print('❌ Error loading project members: $e');
    // 如果获取项目信息失败，至少返回当前用户
    if (authState.user != null && authState.user!['id'] != null) {
      return [
        ProjectMember(
          id: authState.user!['id'] as String,
          name: authState.user!['name'] as String? ?? '未知用户',
          email: authState.user!['email'] as String? ?? '',
          isLead: false,
        ),
      ];
    }
    return [];
  }
});

// 用户信息缓存 Provider（直接从用户 API 获取）
final userInfoProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  if (userId.isEmpty) {
    return {'id': '', 'name': '未分配'};
  }
  
  try {
    print('📡 Fetching user info for: $userId');
    final manifestService = ManifestService();
    final userData = await manifestService.getUser(userId);
    print('✅ Got user data: ${userData['name']}');
    return userData;
  } catch (e) {
    print('❌ Failed to get user info: $e');
    return {'id': userId, 'name': userId}; // 降级显示 ID
  }
});

// 用户名称查找辅助 Provider（使用 userInfoProvider）
final userNameProvider = Provider.family<String, String>((ref, userId) {
  print('👤 userNameProvider called for userId: "$userId"');
  
  if (userId.isEmpty) {
    print('  ⚠️ Empty userId, returning "未分配"');
    return '未分配';
  }
  
  final userInfoAsync = ref.watch(userInfoProvider(userId));
  
  return userInfoAsync.when(
    data: (userData) {
      final name = userData['name'] ?? userId;
      print('  ✅ userNameProvider returning: "$name"');
      return name;
    },
    loading: () {
      print('  ⏳ userNameProvider loading, returning userId: "$userId"');
      return userId;  // 加载中显示 ID
    },
    error: (err, stack) {
      print('  ❌ userNameProvider error: $err, returning userId: "$userId"');
      return userId;  // 错误时显示 ID
    },
  );
});
