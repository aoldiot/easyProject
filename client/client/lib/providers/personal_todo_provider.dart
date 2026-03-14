import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../services/manifest_service.dart';
import 'tenant_provider.dart';

// 个人待办状态管理
class PersonalTodoNotifier extends StateNotifier<AsyncValue<PersonalTodoData>> {
  PersonalTodoNotifier(this._manifestService) : super(const AsyncValue.data(PersonalTodoData()));

  final ManifestService _manifestService;

  Future<void> loadPersonalTodos(String userId) async {
    try {
      print('🚀 开始加载个人待办，用户ID: $userId');
      state = const AsyncValue.loading();
      
      // 并行加载个人任务和缺陷
      final tasksFuture = _loadPersonalTasks(userId);
      final defectsFuture = _loadPersonalDefects(userId);
      
      final results = await Future.wait([tasksFuture, defectsFuture]);
      final tasks = results[0] ;
      final defects = results[1] ;
      
      print('✅ 加载完成 - 任务: ${tasks.length} 个, 缺陷: ${defects.length} 个');
      
      state = AsyncValue.data(PersonalTodoData(
        tasks: tasks,
        defects: defects,
      ));
    } catch (e, st) {
      print('❌ 加载个人待办失败: $e');
      state = AsyncValue.error(e, st);
    }
  }

  Future<List<Task>> _loadPersonalTasks(String userId) async {
    try {
      print('🔍 查询个人任务，用户ID: $userId');
      
      // 查询分配给当前用户的任务
      // 注意：tasks表的assignee可能存储的是用户名而不是用户ID
      // 只获取 taskType 为 task 的任务
      final tasks = await _manifestService.getTasks(queryParams: {'taskType_eq': 'task'});
      
      print('🔍 查询到 ${tasks.length} 个任务');
      
      print('🔍 解析后得到 ${tasks.length} 个任务');
      
      return tasks;
    } catch (e) {
      print('❌ 加载个人任务失败: $e');
      return [];
    }
  }

  Future<List<Task>> _loadPersonalDefects(String userId) async {
    try {
      print('🔍 查询个人缺陷，用户ID: $userId');
      
      // 查询分配给当前用户的缺陷（taskType='bug'的任务）
      final defects = await _manifestService.getDefects();
      
      print('🔍 分配给用户 ${userId} 的总共有 ${defects.length} 个缺陷');
      
      return defects;
    } catch (e) {
      print('❌ 加载个人缺陷失败: $e');
      return [];
    }
  }

  Future<void> refreshPersonalTodos(String userId) async {
    await loadPersonalTodos(userId);
  }

  // 加载个人待办（支持团队数据隔离）
  Future<void> loadPersonalTodosWithIsolation(String userId) async {
    try {
      print('🚀 开始加载个人待办（支持团队隔离），用户ID: $userId');
      state = const AsyncValue.loading();
      
      // 并行加载个人任务和缺陷（支持团队隔离）
      final tasksFuture = _loadPersonalTasksWithIsolation(userId);
      final defectsFuture = _loadPersonalDefectsWithIsolation(userId);
      
      final results = await Future.wait([tasksFuture, defectsFuture]);
      final tasks = results[0] ;
      final defects = results[1] ;
      
      print('✅ 加载完成 - 任务: ${tasks.length} 个, 缺陷: ${defects.length} 个');
      
      state = AsyncValue.data(PersonalTodoData(
        tasks: tasks,
        defects: defects,
      ));
    } catch (e, st) {
      print('❌ 加载个人待办失败: $e');
      state = AsyncValue.error(e, st);
    }
  }

  // 加载个人任务（团队管理功能已移除，只查询个人数据）
  Future<List<Task>> _loadPersonalTasksWithIsolation(String userId) async {
    try {
      print('🔍 查询个人任务，用户ID: $userId');
      
      // 查询个人数据：tenant_id = 用户ID
      // 只获取 taskType 为 task 的任务
      final personalTasks = await _manifestService.getTasks(queryParams: {'taskType_eq': 'task'});
      
      print('🔍 查询到 ${personalTasks.length} 个任务（个人数据）');
      return personalTasks;
    } catch (e) {
      print('❌ 加载个人任务失败: $e');
      return [];
    }
  }

  // 加载个人缺陷（团队管理功能已移除，只查询个人数据）
  Future<List<Task>> _loadPersonalDefectsWithIsolation(String userId) async {
    try {
      print('🔍 查询个人缺陷，用户ID: $userId');
      
      // 查询个人数据：tenant_id = 用户ID
      final personalDefects = await _manifestService.getDefects();
      
      print('🔍 查询到 ${personalDefects.length} 个缺陷（个人数据）');
      return personalDefects;
    } catch (e) {
      print('❌ 加载个人缺陷失败: $e');
      return [];
    }
  }
}

// 个人待办数据模型
class PersonalTodoData {
  final List<Task> tasks;
  final List<Task> defects; // 现在缺陷也是Task类型

  const PersonalTodoData({
    this.tasks = const [],
    this.defects = const [],
  });

  PersonalTodoData copyWith({
    List<Task>? tasks,
    List<Task>? defects,
  }) {
    return PersonalTodoData(
      tasks: tasks ?? this.tasks,
      defects: defects ?? this.defects,
    );
  }

  // 获取所有待办事项（任务和缺陷）
  List<PersonalTodoItem> get allTodos {
    final List<PersonalTodoItem> todos = [];
    
    // 添加任务
    for (final task in tasks) {
      todos.add(PersonalTodoItem.task(task));
    }
    
    // 添加缺陷
    for (final defect in defects) {
      todos.add(PersonalTodoItem.defect(defect));
    }
    
    // 按优先级和创建时间排序
    todos.sort((a, b) {
      // 先按优先级排序
      final priorityComparison = _comparePriority(a.priority, b.priority);
      if (priorityComparison != 0) return priorityComparison;
      
      // 再按创建时间排序（最新的在前）
      return b.createdAt.compareTo(a.createdAt);
    });
    
    return todos;
  }

  int _comparePriority(TodoPriority a, TodoPriority b) {
    const priorityOrder = {
      TodoPriority.urgent: 0,
      TodoPriority.high: 1,
      TodoPriority.medium: 2,
      TodoPriority.low: 3,
    };
    
    return priorityOrder[a]!.compareTo(priorityOrder[b]!);
  }

  // 统计信息
  int get totalTasks => tasks.length;
  int get totalDefects => defects.length;
  int get totalTodos => totalTasks + totalDefects;
  
  int get urgentTodos => allTodos.where((todo) => todo.priority == TodoPriority.urgent).length;
  int get highPriorityTodos => allTodos.where((todo) => todo.priority == TodoPriority.high).length;
}

// 个人待办事项统一模型
class PersonalTodoItem {
  final String id;
  final String title;
  final String description;
  final TodoPriority priority;
  final TodoStatus status;
  final DateTime createdAt;
  final DateTime? dueDate;
  final String projectId;
  final TodoType type;
  final int progress;

  const PersonalTodoItem._({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.dueDate,
    required this.projectId,
    required this.type,
    this.progress = 0,
  });

  factory PersonalTodoItem.task(Task task) {
    return PersonalTodoItem._(
      id: task.id,
      title: task.title,
      description: task.description,
      priority: _mapTaskPriority(task.priority),
      status: _mapTaskStatus(task.status),
      createdAt: task.startTime,
      dueDate: task.endTime,
      projectId: task.projectsId,
      type: TodoType.task,
      progress: task.progress,
    );
  }

  factory PersonalTodoItem.defect(Task defect) {
    return PersonalTodoItem._(
      id: defect.id,
      title: defect.title,
      description: defect.description,
      priority: _mapTaskPriority(defect.priority),
      status: _mapTaskStatus(defect.status),
      createdAt: defect.startTime,
      dueDate: defect.endTime,
      projectId: defect.projectsId,
      type: TodoType.defect,
      progress: defect.progress,
    );
  }

  static TodoPriority _mapTaskPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return TodoPriority.low;
      case TaskPriority.medium:
        return TodoPriority.medium;
      case TaskPriority.high:
        return TodoPriority.high;
      case TaskPriority.urgent:
        return TodoPriority.urgent;
    }
  }


  static TodoStatus _mapTaskStatus(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return TodoStatus.todo;
      case TaskStatus.inProgress:
        return TodoStatus.inProgress;
      case TaskStatus.completed:
        return TodoStatus.completed;
      case TaskStatus.blocked:
        return TodoStatus.blocked;
      case TaskStatus.cancelled:
        return TodoStatus.cancelled;
      case TaskStatus.closed:
        return TodoStatus.cancelled; // 关闭状态映射为已取消
    }
  }

}

// 统一的待办优先级枚举
enum TodoPriority {
  low('低'),
  medium('中'),
  high('高'),
  urgent('紧急');

  const TodoPriority(this.displayName);
  final String displayName;
}

// 统一的待办状态枚举
enum TodoStatus {
  todo('待办'),
  inProgress('进行中'),
  completed('已完成'),
  blocked('阻塞'),
  cancelled('已取消');

  const TodoStatus(this.displayName);
  final String displayName;
}

// 待办类型枚举
enum TodoType {
  task('任务'),
  defect('缺陷');

  const TodoType(this.displayName);
  final String displayName;
}

// 个人待办提供者
final personalTodoProvider = StateNotifierProvider<PersonalTodoNotifier, AsyncValue<PersonalTodoData>>((ref) {
  return PersonalTodoNotifier(ref.watch(manifestServiceProvider));
});

// 当前用户的个人待办
final currentUserPersonalTodosProvider = Provider<AsyncValue<PersonalTodoData>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  final personalTodos = ref.watch(personalTodoProvider);
  
  if (userId == null) {
    return const AsyncValue.data(PersonalTodoData());
  }
  
  return personalTodos;
});

// 个人待办搜索关键词
final personalTodoSearchKeywordProvider = StateProvider<String>((ref) => '');

// 个人待办分类状态
final personalTodoCategoryProvider = StateProvider<TodoCategory>((ref) => TodoCategory.all);

// 待办分类枚举
enum TodoCategory {
  all('全部待办'),
  task('任务'),
  defect('缺陷');

  const TodoCategory(this.displayName);
  final String displayName;
}

// 个人待办筛选条件
final personalTodoFilterStatusProvider = StateProvider<TodoStatus?>((ref) => null);
final personalTodoFilterPriorityProvider = StateProvider<TodoPriority?>((ref) => null);
final personalTodoFilterTypeProvider = StateProvider<TodoType?>((ref) => null);

// 筛选后的个人待办列表
final filteredPersonalTodosProvider = Provider<List<PersonalTodoItem>>((ref) {
  final personalTodosAsync = ref.watch(currentUserPersonalTodosProvider);
  final searchKeyword = ref.watch(personalTodoSearchKeywordProvider);
  final status = ref.watch(personalTodoFilterStatusProvider);
  final priority = ref.watch(personalTodoFilterPriorityProvider);
  final type = ref.watch(personalTodoFilterTypeProvider);
  final category = ref.watch(personalTodoCategoryProvider);

  return personalTodosAsync.when(
    data: (personalTodos) {
      List<PersonalTodoItem> filteredTodos = personalTodos.allTodos;

      // 根据分类筛选
      switch (category) {
        case TodoCategory.task:
          filteredTodos = filteredTodos.where((todo) => todo.type == TodoType.task).toList();
          break;
        case TodoCategory.defect:
          filteredTodos = filteredTodos.where((todo) => todo.type == TodoType.defect).toList();
          break;
        case TodoCategory.all:
          // 不进行类型筛选
          break;
      }

      // 根据搜索关键词筛选
      if (searchKeyword.isNotEmpty) {
        filteredTodos = filteredTodos.where((todo) =>
            todo.title.toLowerCase().contains(searchKeyword.toLowerCase()) ||
            todo.description.toLowerCase().contains(searchKeyword.toLowerCase())
        ).toList();
      }

      // 根据状态筛选
      if (status != null) {
        filteredTodos = filteredTodos.where((todo) => todo.status == status).toList();
      }

      // 根据优先级筛选
      if (priority != null) {
        filteredTodos = filteredTodos.where((todo) => todo.priority == priority).toList();
      }

      // 根据类型筛选
      if (type != null) {
        filteredTodos = filteredTodos.where((todo) => todo.type == type).toList();
      }

      return filteredTodos;
    },
    loading: () => <PersonalTodoItem>[],
    error: (_, __) => <PersonalTodoItem>[],
  );
});

// 待办优先级颜色映射
extension TodoPriorityExtension on TodoPriority {
  String get colorHex {
    switch (this) {
      case TodoPriority.low:
        return '#10B981'; // 绿色
      case TodoPriority.medium:
        return '#F59E0B'; // 黄色
      case TodoPriority.high:
        return '#EF4444'; // 红色
      case TodoPriority.urgent:
        return '#DC2626'; // 深红色
    }
  }
}

// 待办状态颜色映射
extension TodoStatusExtension on TodoStatus {
  String get colorHex {
    switch (this) {
      case TodoStatus.todo:
        return '#6B7280'; // 灰色
      case TodoStatus.inProgress:
        return '#3B82F6'; // 蓝色
      case TodoStatus.completed:
        return '#10B981'; // 绿色
      case TodoStatus.blocked:
        return '#EF4444'; // 红色
      case TodoStatus.cancelled:
        return '#9CA3AF'; // 浅灰色
    }
  }
}

// 待办类型颜色映射
extension TodoTypeExtension on TodoType {
  String get colorHex {
    switch (this) {
      case TodoType.task:
        return '#3B82F6'; // 蓝色
      case TodoType.defect:
        return '#EF4444'; // 红色
    }
  }
}
