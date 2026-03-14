import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/personal_todo_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/tenant_provider.dart';
import '../providers/project_provider.dart';
import '../widgets/personal_todo_card.dart';
import '../widgets/personal_todo_filter_bar.dart';
import '../widgets/personal_todo_stats.dart';
import '../widgets/task_detail_dialog.dart';
import '../widgets/defect_detail_dialog.dart';
import '../models/task.dart';
import '../models/defect.dart';
import '../models/project.dart';
import 'personal_todo_detail_screen.dart';

class PersonalTodoScreen extends ConsumerStatefulWidget {
  const PersonalTodoScreen({super.key});

  @override
  ConsumerState<PersonalTodoScreen> createState() => _PersonalTodoScreenState();
}

class _PersonalTodoScreenState extends ConsumerState<PersonalTodoScreen> {
  @override
  void initState() {
    super.initState();
    // 页面初始化时加载个人待办
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPersonalTodos();
    });
  }

  void _loadPersonalTodos() {
    final userId = ref.read(currentUserIdProvider);
    if (userId != null) {
      // 暂时使用基本查询方法，避免teamId字段问题
      ref.read(personalTodoProvider.notifier).loadPersonalTodos(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    
    if (!authState.isLoggedIn) {
      return Center(
        child: Text(
          '请先登录',
          style: TextStyle(
            fontSize: 18,
            color: colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 页面标题
          Row(
            children: [
              Icon(
                Icons.assignment,
                size: 28,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Text(
                '个人待办',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              // 刷新按钮
              IconButton(
                onPressed: _loadPersonalTodos,
                icon: Icon(
                  Icons.refresh,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
                tooltip: '刷新',
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // 统计信息
          const PersonalTodoStats(),
          const SizedBox(height: 16),
          
          // 搜索和筛选区域
          _buildSearchAndFilterSection(context, ref),
          const SizedBox(height: 16),
          
          // 待办列表
          Expanded(
            child: _buildTodoTable(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterSection(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final searchKeyword = ref.watch(personalTodoSearchKeywordProvider);
    final filteredTodos = ref.watch(filteredPersonalTodosProvider);
    
    return Row(
      children: [
        // 搜索框
        Expanded(
          flex: 2,
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: colorScheme.outline.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: '搜索 (⌘+G)',
                hintStyle: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.5),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  size: 18,
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
                suffixIcon: searchKeyword.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          size: 16,
                          color: colorScheme.onSurface.withOpacity(0.5),
                        ),
                        onPressed: () {
                          ref.read(personalTodoSearchKeywordProvider.notifier).state = '';
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface,
              ),
              onChanged: (value) {
                ref.read(personalTodoSearchKeywordProvider.notifier).state = value;
              },
            ),
          ),
        ),
        const SizedBox(width: 16),
        
        // 类型筛选
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colorScheme.outline.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: ref.watch(personalTodoFilterTypeProvider)?.name,
              hint: Text(
                '类型 ⌄',
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text(
                    '全部类型',
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                ...TodoType.values.map((type) => DropdownMenuItem<String>(
                  value: type.name,
                  child: Text(
                    type.displayName,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurface,
                    ),
                  ),
                )),
              ],
              onChanged: (value) {
                if (value == null) {
                  ref.read(personalTodoFilterTypeProvider.notifier).state = null;
                } else {
                  ref.read(personalTodoFilterTypeProvider.notifier).state = 
                      TodoType.values.firstWhere((type) => type.name == value);
                }
              },
            ),
          ),
        ),
        const SizedBox(width: 16),
        
        // 项目计数
        Text(
          '${filteredTodos.length} 个事项',
          style: TextStyle(
            fontSize: 14,
            color: colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildTodoTable(BuildContext context, WidgetRef ref) {
    final personalTodosAsync = ref.watch(currentUserPersonalTodosProvider);
    final filteredTodos = ref.watch(filteredPersonalTodosProvider);
    
    return personalTodosAsync.when(
      data: (personalTodos) {
        if (filteredTodos.isEmpty) {
          return _buildEmptyState();
        }
        
        return RefreshIndicator(
          onRefresh: () async {
            _loadPersonalTodos();
          },
          child: Column(
            children: [
              // 表头
              _buildTableHeader(context),
              const SizedBox(height: 8),
              // 表格内容
              Expanded(
                child: ListView.builder(
                  itemCount: filteredTodos.length,
                  itemBuilder: (context, index) {
                    final todo = filteredTodos[index];
                    return _buildTableRow(context, todo);
                  },
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              '加载失败',
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPersonalTodos,
              child: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // 标题列
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Text(
                  '标题',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.unfold_more,
                  size: 16,
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
              ],
            ),
          ),
          // 优先级列
          Expanded(
            flex: 1,
            child: Text(
              '优先级',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // 状态列
          Expanded(
            flex: 1,
            child: Text(
              '状态',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // 开始时间列
          Expanded(
            flex: 1,
            child: Text(
              '开始时间',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // 结束时间列
          Expanded(
            flex: 1,
            child: Text(
              '结束时间',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // 所属列
          Expanded(
            flex: 2,
            child: Text(
              '所属',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, PersonalTodoItem todo) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () => _handleTodoTap(todo),
        child: Row(
          children: [
            // 标题列
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  // 类型图标
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Color(int.parse(todo.type.colorHex.replaceFirst('#', '0xFF'))),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      todo.type == TodoType.task ? Icons.task_alt : Icons.bug_report,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // 优先级列
            Expanded(
              flex: 1,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Color(int.parse(todo.priority.colorHex.replaceFirst('#', '0xFF'))).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Color(int.parse(todo.priority.colorHex.replaceFirst('#', '0xFF'))).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    todo.priority.displayName,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(int.parse(todo.priority.colorHex.replaceFirst('#', '0xFF'))),
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            // 状态列
            Expanded(
              flex: 1,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Color(int.parse(todo.status.colorHex.replaceFirst('#', '0xFF'))).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Color(int.parse(todo.status.colorHex.replaceFirst('#', '0xFF'))).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    todo.status.displayName,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(int.parse(todo.status.colorHex.replaceFirst('#', '0xFF'))),
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            // 开始时间列
            Expanded(
              flex: 1,
              child: Text(
                _formatDate(todo.createdAt),
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            // 结束时间列
            Expanded(
              flex: 1,
              child: Text(
                todo.dueDate != null ? _formatDate(todo.dueDate!) : '-',
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            // 所属列
            Expanded(
              flex: 2,
              child: Consumer(
                builder: (context, ref, child) {
                  final projectsAsync = ref.watch(projectProvider);
                  return projectsAsync.when(
                    data: (projects) {
                      final project = projects.firstWhere(
                        (p) => p.id == todo.projectId,
                        orElse: () => Project(
                          id: todo.projectId,
                          name: '未知项目',
                          identifier: '',
                          createTime: DateTime.now(),
                          updateTime: DateTime.now(),
                        ),
                      );
                      return Text(
                        project.name,
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                    loading: () => Text(
                      '加载中...',
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                    error: (_, __) => Text(
                      '未知项目',
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 64,
            color: colorScheme.primary.withOpacity(0.6),
          ),
          const SizedBox(height: 16),
          Text(
            '暂无待办事项',
            style: TextStyle(
              fontSize: 18,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '您当前没有需要处理的任务或缺陷',
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTodoTap(PersonalTodoItem todo) {
    // 根据待办类型弹出对应的详情页面
    if (todo.type == TodoType.task) {
      // 从个人待办数据中获取原始任务对象
      final personalTodosAsync = ref.read(currentUserPersonalTodosProvider);
      personalTodosAsync.whenData((personalTodos) {
        final originalTask = personalTodos.tasks.firstWhere(
          (task) => task.id == todo.id,
          orElse: () => throw Exception('Task not found'),
        );
        
        showDialog(
          context: context,
          builder: (context) => TaskDetailDialog(task: originalTask),
        );
      });
    } else if (todo.type == TodoType.defect) {
      // 从个人待办数据中获取原始缺陷对象
      final personalTodosAsync = ref.read(currentUserPersonalTodosProvider);
      personalTodosAsync.whenData((personalTodos) {
        final originalDefect = personalTodos.defects.firstWhere(
          (defect) => defect.id == todo.id,
          orElse: () => throw Exception('Defect not found'),
        );
        
        showDialog(
          context: context,
          builder: (context) => DefectDetailDialog(defect: originalDefect as Task),
        );
      });
    }
  }

  void _handleStatusChange(PersonalTodoItem todo, TodoStatus newStatus) {
    // TODO: 实现状态更新逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${todo.title} 状态已更新为 ${newStatus.displayName}'),
        duration: const Duration(seconds: 2),
      ),
    );
    
    // 刷新数据
    _loadPersonalTodos();
  }
}
