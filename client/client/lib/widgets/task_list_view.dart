import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../utils/error_handler.dart';
import 'edit_task_dialog.dart';
import 'create_task_dialog.dart';

// 编辑状态提供者
final editingTaskProvider = StateProvider<String?>((ref) => null);
final editingFieldProvider = StateProvider<String?>((ref) => null);


class TaskListView extends ConsumerWidget {
  const TaskListView({super.key});

  // 构建可调整列宽的表头
  Widget _buildResizableHeader(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    final columnWidths = ref.watch(columnWidthsProvider);
    final columnTitles = ['编号', '标题', '状态', '优先级', '负责人', '开始时间', '结束时间'];
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Space for collapse/expand button to match content rows
          const SizedBox(width: 24),
          
          for (int i = 0; i < columnTitles.length && i < columnWidths.length; i++) ...[
            SizedBox(
              width: columnWidths[i],
              child: Text(
                columnTitles[i],
                style: const TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (i < columnTitles.length - 1) // 不在最后一列后面添加分隔符
              _buildColumnResizer(context, ref, i, colorScheme),
          ],
          const SizedBox(width: 40), // 操作列宽度
        ],
      ),
    );
  }

  // 构建列分隔符
  Widget _buildColumnDivider(ColorScheme colorScheme) {
    return Container(
      width: 8,
      height: 20,
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
    );
  }

  // 构建列宽调整器
  Widget _buildColumnResizer(BuildContext context, WidgetRef ref, int columnIndex, ColorScheme colorScheme) {
    return GestureDetector(
      onPanUpdate: (details) {
        final columnWidths = ref.read(columnWidthsProvider);
        final newWidths = List<double>.from(columnWidths);
        
        // 检查索引是否在有效范围内
        if (columnIndex >= 0 && columnIndex < newWidths.length) {
          // 调整当前列宽度
          newWidths[columnIndex] = (newWidths[columnIndex] + details.delta.dx).clamp(50.0, 400.0);
          
          ref.read(columnWidthsProvider.notifier).state = newWidths;
        }
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        child: Container(
          width: 8,
          height: 20,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: colorScheme.outline.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
          child: Center(
            child: Container(
              width: 2,
              height: 16,
              color: colorScheme.outline.withOpacity(0.5),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hierarchicalTasks = ref.watch(flattenedTasksProvider);
    final originalTasks = ref.watch(filteredTasksProvider); // 备用的原始任务列表
    final colorScheme = Theme.of(context).colorScheme;
    
// 调试信息已移除

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // 任务列表表格
          Expanded(
            child: Card(
              child: Column(
                children: [
                  // 可调整列宽的表头
                  _buildResizableHeader(context, ref, colorScheme),
                  
                  // 任务列表
                  Expanded(
                    child: _buildTaskList(context, ref, hierarchicalTasks, originalTasks),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 64,
            color: colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            '暂无任务',
            style: TextStyle(
              fontSize: 18,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '点击"新建"开始创建您的第一个任务',
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, WidgetRef ref, List<HierarchicalTask> hierarchicalTasks, List<Task> originalTasks) {
    // 如果层级任务为空但原始任务不为空，显示原始任务（作为顶级任务）
    if (hierarchicalTasks.isEmpty && originalTasks.isNotEmpty) {
      print('🔄 显示原始任务列表，因为层级任务为空');
      return ListView.builder(
        itemCount: originalTasks.length,
        itemBuilder: (context, index) {
          final task = originalTasks[index];
          // 将原始任务包装为层级任务显示
          final hierarchicalTask = HierarchicalTask(
            task: task,
            children: [],
            level: 0,
            hierarchicalNumber: (index + 1).toString(),
          );
          return _buildHierarchicalTaskItem(context, ref, hierarchicalTask);
        },
      );
    }
    
    // 如果没有任务，显示空状态
    if (hierarchicalTasks.isEmpty) {
      return _buildEmptyState(context);
    }
    
    // 正常显示层级任务
    return ListView.builder(
      itemCount: hierarchicalTasks.length,
      itemBuilder: (context, index) {
        final hierarchicalTask = hierarchicalTasks[index];
        return _buildHierarchicalTaskItem(context, ref, hierarchicalTask);
      },
    );
  }

  Widget _buildHierarchicalTaskItem(BuildContext context, WidgetRef ref, HierarchicalTask hierarchicalTask) {
    final task = hierarchicalTask.task;
    final level = hierarchicalTask.level;
    final hasChildren = hierarchicalTask.hasChildren;
    final colorScheme = Theme.of(context).colorScheme;
    final collapseState = ref.watch(taskCollapseStateProvider);
    final isCollapsed = collapseState[task.id] ?? false;
    final columnWidths = ref.watch(columnWidthsProvider);

    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            // 折叠/展开按钮（无缩进层级）
            if (hasChildren) ...[
              IconButton(
                icon: Icon(
                  isCollapsed ? Icons.keyboard_arrow_right : Icons.keyboard_arrow_down,
                  size: 16,
                ),
                onPressed: () {
                  final currentState = ref.read(taskCollapseStateProvider);
                  ref.read(taskCollapseStateProvider.notifier).state = {
                    ...currentState,
                    task.id: !isCollapsed,
                  };
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              ),
            ] else ...[
              const SizedBox(width: 24), // 占位符，保持对齐
            ],
            
            // 编号
            SizedBox(
              width: columnWidths[0],
              child: _buildTaskIdWithCopy(context, hierarchicalTask, colorScheme),
            ),
            _buildColumnDivider(colorScheme),
            
            // 标题
            SizedBox(
              width: columnWidths[1],
              child: Row(
                children: [
                  if (task.icon != null) ...[
                    Text(task.icon!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _buildEditableTitle(context, ref, task, level, colorScheme),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.add, size: 12),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => CreateTaskDialog(
                          projectId: task.projectsId,
                          parentTaskId: task.id, // 设置父任务ID
                        ),
                      );
                    },
                    tooltip: '添加子任务',
                    iconSize: 12,
                    constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                  ),
                ],
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 状态
            SizedBox(
              width: columnWidths[2],
              child: _buildEditableStatus(context, ref, task, colorScheme),
            ),
            _buildColumnDivider(colorScheme),
            
            // 优先级
            SizedBox(
              width: columnWidths[3],
              child: _buildEditablePriority(context, ref, task, colorScheme),
            ),
            _buildColumnDivider(colorScheme),
            
            // 负责人
            SizedBox(
              width: columnWidths[4],
              child: _buildEditableAssignee(context, ref, task, colorScheme),
            ),
            _buildColumnDivider(colorScheme),
            
            // 开始时间
            SizedBox(
              width: columnWidths[5],
              child: _buildEditableDate(context, ref, task, 'start', colorScheme),
            ),
            _buildColumnDivider(colorScheme),
            
            // 结束时间
            SizedBox(
              width: columnWidths[6],
              child: _buildEditableDate(context, ref, task, 'end', colorScheme),
            ),
            
            // 操作按钮
            SizedBox(
              width: 40,
              child: PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color: colorScheme.onSurface.withOpacity(0.6),
                  size: 16,
                ),
                onSelected: (value) {
                  _handleTaskAction(context, ref, task, value);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 16),
                        SizedBox(width: 8),
                        Text('编辑'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'duplicate',
                    child: Row(
                      children: [
                        Icon(Icons.copy, size: 16),
                        SizedBox(width: 8),
                        Text('复制'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'archive',
                    child: Row(
                      children: [
                        Icon(Icons.archive, size: 16),
                        SizedBox(width: 8),
                        Text('归档'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 16, color: Colors.red),
                        SizedBox(width: 8),
                        Text('删除', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildTaskItem(BuildContext context, WidgetRef ref, Task task) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => EditTaskDialog(task: task),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
          // 编号
          Expanded(
            flex: 1,
            child: Text(
              task.id,
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.7),
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
          
          // 标题
          Expanded(
            flex: 3,
            child: Row(
              children: [
                if (task.icon != null) ...[
                  Text(task.icon!, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    task.title,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusChip(task.status),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add, size: 16),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => CreateTaskDialog(projectId: task.projectsId),
                    );
                  },
                  tooltip: '添加子任务',
                ),
              ],
            ),
          ),
          
          // 负责人
          Expanded(
            flex: 1,
            child: Row(
              children: [
                Consumer(
                  builder: (context, ref, child) {
                    final userName = ref.watch(userNameProvider(task.assignee));
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: colorScheme.primary.withOpacity(0.1),
                          child: Text(
                            userName.isNotEmpty ? userName[0].toUpperCase() : '?',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            userName,
                            style: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.7),
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          
          // 开始时间
          Expanded(
            flex: 1,
            child: Text(
              _formatDate(task.startTime),
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ),
          
          // 结束时间
          Expanded(
            flex: 1,
            child: Text(
              _formatDate(task.endTime),
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ),
          
          // 优先级
          Expanded(
            flex: 1,
            child: _buildPriorityChip(task.priority),
          ),
          
          // 操作按钮
          SizedBox(
            width: 40,
            child: PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: colorScheme.onSurface.withOpacity(0.6),
                size: 16,
              ),
              onSelected: (value) {
                _handleTaskAction(context, ref, task, value);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 16),
                      SizedBox(width: 8),
                      Text('编辑'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'duplicate',
                  child: Row(
                    children: [
                      Icon(Icons.copy, size: 16),
                      SizedBox(width: 8),
                      Text('复制'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      Icon(Icons.archive, size: 16),
                      SizedBox(width: 8),
                      Text('归档'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 16, color: Colors.red),
                      SizedBox(width: 8),
                      Text('删除', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildStatusChip(TaskStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: _getStatusColor(status).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildPriorityChip(TaskPriority priority) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _getPriorityColor(priority).withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: _getPriorityColor(priority).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        priority.displayName,
        style: TextStyle(
          color: _getPriorityColor(priority),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // 紧凑型优先级标签
  Widget _buildCompactPriorityChip(TaskPriority priority) {
    return GestureDetector(
      onTap: () {
        // 可以在这里添加点击编辑优先级的逻辑
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: _getPriorityColor(priority).withOpacity(0.15),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: _getPriorityColor(priority).withOpacity(0.4),
            width: 0.5,
          ),
        ),
        child: Text(
          priority.displayName,
          style: TextStyle(
            color: _getPriorityColor(priority),
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // 紧凑型状态标签
  Widget _buildCompactStatusChip(TaskStatus status) {
    return GestureDetector(
      onTap: () {
        // 可以在这里添加点击编辑状态的逻辑
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: _getStatusColor(status).withOpacity(0.15),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: _getStatusColor(status).withOpacity(0.4),
            width: 0.5,
          ),
        ),
        child: Text(
          status.displayName,
          style: TextStyle(
            color: _getStatusColor(status),
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Colors.grey;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.completed:
        return Colors.green;
      case TaskStatus.blocked:
        return Colors.red;
      case TaskStatus.cancelled:
        return Colors.grey.shade400;
      case TaskStatus.closed:
        return Colors.grey.shade600;
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.urgent:
        return Colors.red.shade800;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.month}月${date.day}日';
  }

  void _handleTaskAction(BuildContext context, WidgetRef ref, Task task, String action) {
    switch (action) {
      case 'edit':
        showDialog(
          context: context,
          builder: (context) => EditTaskDialog(task: task),
        );
        break;
      case 'duplicate':
        // 复制任务 - 可以在这里实现复制逻辑
        break;
      case 'archive':
        // 归档任务 - 可以在这里实现归档逻辑
        break;
      case 'delete':
        _showDeleteConfirmation(context, ref, task);
        break;
    }
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除任务 "${task.title}" 吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await ref.read(taskListProvider.notifier).deleteTask(
                  taskId: task.id,
                  projectId: task.projectsId,
                );
                if (context.mounted) {
                  ErrorHandler.showSuccessSnackBar(context, '任务已删除');
                }
              } catch (e) {
                if (context.mounted) {
                  ErrorHandler.showErrorSnackBar(context, e);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  // 任务编号显示和复制功能
  Widget _buildTaskIdWithCopy(BuildContext context, HierarchicalTask hierarchicalTask, ColorScheme colorScheme) {
    final task = hierarchicalTask.task;
    final hierarchicalNumber = hierarchicalTask.hierarchicalNumber;
    
    return Row(
      children: [
        Expanded(
          child: Text(
            hierarchicalNumber,
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.7),
              fontFamily: 'monospace',
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: () {
            Clipboard.setData(ClipboardData(text: task.id));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('已复制任务ID: ${task.id}'),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          child: Icon(
            Icons.copy,
            size: 12,
            color: colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  // 内联编辑标题
  Widget _buildEditableTitle(BuildContext context, WidgetRef ref, Task task, int level, ColorScheme colorScheme) {
    final editingTask = ref.watch(editingTaskProvider);
    final editingField = ref.watch(editingFieldProvider);
    final isEditing = editingTask == task.id && editingField == 'title';

    // 计算缩进距离，每个层级缩进20像素
    final indentWidth = level * 20.0;

    if (isEditing) {
      return Padding(
        padding: EdgeInsets.only(left: indentWidth),
        child: TextField(
          autofocus: true,
          controller: TextEditingController(text: task.title),
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) async {
            if (value.trim().isNotEmpty) {
              await _updateTask(ref, task, {'title': value.trim()});
            }
            ref.read(editingTaskProvider.notifier).state = null;
            ref.read(editingFieldProvider.notifier).state = null;
          },
          onTapOutside: (_) {
            ref.read(editingTaskProvider.notifier).state = null;
            ref.read(editingFieldProvider.notifier).state = null;
          },
        ),
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onDoubleTap: () {
          ref.read(editingTaskProvider.notifier).state = task.id;
          ref.read(editingFieldProvider.notifier).state = 'title';
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.transparent),
          ),
          child: Padding(
            padding: EdgeInsets.only(left: indentWidth),
            child: Text(
              task.title,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  // 内联编辑负责人
  Widget _buildEditableAssignee(BuildContext context, WidgetRef ref, Task task, ColorScheme colorScheme) {
    final membersAsync = ref.watch(projectMembersProvider(task.projectsId));
    
    return membersAsync.when(
      data: (members) {
        if (members.isEmpty) {
          return GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('暂无项目成员')),
              );
            },
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.grey.withOpacity(0.3),
                  child: const Icon(
                    Icons.person_off,
                    size: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text(
                      '暂无项目成员',
                      style: TextStyle(
                        color: colorScheme.onSurface.withOpacity(0.4),
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return PopupMenuButton<String>(
          tooltip: '点击更改负责人',
          onSelected: (selectedAssignee) async {
            await _updateTask(ref, task, {'assignee': selectedAssignee});
          },
          itemBuilder: (context) => [
            // 添加"未分配"选项
            PopupMenuItem<String>(
              value: '',
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.grey.withOpacity(0.3),
                    child: const Icon(
                      Icons.person_off,
                      size: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('未分配'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            // 添加项目成员选项
            ...members.map((member) {
              return PopupMenuItem<String>(
                value: member.name,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: member.isLead 
                        ? Colors.orange.withOpacity(0.2)
                        : Theme.of(context).colorScheme.primary.withOpacity(0.2),
                      child: Text(
                        member.name.isNotEmpty ? member.name[0] : '?',
                        style: TextStyle(
                          fontSize: 12,
                          color: member.isLead 
                            ? Colors.orange
                            : Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            member.name,
                            style: const TextStyle(fontSize: 14),
                          ),
                          if (member.isLead)
                            Text(
                              '项目负责人',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.orange.withOpacity(0.8),
                              ),
                            ),
                          if (member.email != null)
                            Text(
                              member.email!,
                              style: TextStyle(
                                fontSize: 10,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ].cast<PopupMenuEntry<String>>(),
          child: Row(
            children: [
              Consumer(
                builder: (context, ref, child) {
                  final userName = ref.watch(userNameProvider(task.assignee));
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: colorScheme.primary.withOpacity(0.1),
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : '?',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Text(
                            userName.isEmpty ? '点击设置负责人' : userName,
                            style: TextStyle(
                              color: userName.isEmpty 
                                ? colorScheme.onSurface.withOpacity(0.4)
                                : colorScheme.onSurface.withOpacity(0.7),
                              fontSize: 12,
                              fontStyle: userName.isEmpty ? FontStyle.italic : FontStyle.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
      loading: () => Row(
        children: [
          const SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 1),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                '加载中...',
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.4),
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ],
      ),
      error: (error, _) => GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('加载失败: $error')),
          );
        },
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              size: 12,
              color: colorScheme.error,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  '加载失败，点击重试',
                  style: TextStyle(
                    color: colorScheme.error,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 内联编辑日期
  Widget _buildEditableDate(BuildContext context, WidgetRef ref, Task task, String type, ColorScheme colorScheme) {
    final date = type == 'start' ? task.startTime : task.endTime;
    
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            helpText: type == 'start' ? '选择开始日期' : '选择结束日期',
          );
          if (picked != null) {
            final field = type == 'start' ? 'startTime' : 'endTime';
            await _updateTask(ref, task, {field: picked.toIso8601String().split('T')[0]});
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(
                type == 'start' ? Icons.play_arrow : Icons.stop,
                size: 12,
                color: colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _formatDate(date),
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.7),
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 内联编辑状态
  Widget _buildEditableStatus(BuildContext context, WidgetRef ref, Task task, ColorScheme colorScheme) {
    return PopupMenuButton<TaskStatus>(
      tooltip: '点击更改状态',
      onSelected: (status) async {
        await _updateTask(ref, task, {'status': _mapStatusToServer(status)});
      },
      itemBuilder: (context) => TaskStatus.values.map((status) {
        return PopupMenuItem(
          value: status,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getStatusColor(status),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(status.displayName),
            ],
          ),
        );
      }).toList(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: _buildStatusChip(task.status),
      ),
    );
  }

  // 内联编辑优先级
  Widget _buildEditablePriority(BuildContext context, WidgetRef ref, Task task, ColorScheme colorScheme) {
    return PopupMenuButton<TaskPriority>(
      tooltip: '点击更改优先级',
      onSelected: (priority) async {
        await _updateTask(ref, task, {'priority': _mapPriorityToServer(priority)});
      },
      itemBuilder: (context) => TaskPriority.values.map((priority) {
        return PopupMenuItem(
          value: priority,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getPriorityColor(priority),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(priority.displayName),
            ],
          ),
        );
      }).toList(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: _buildPriorityChip(task.priority),
      ),
    );
  }

  // 旧的 _showAssigneeMenu 方法已被移除，现在使用 PopupMenuButton

  // 显示状态菜单
  void _showStatusMenu(BuildContext context, WidgetRef ref, Task task) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(100, 100, 100, 100),
      items: TaskStatus.values.map((status) {
        return PopupMenuItem(
          value: status,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getStatusColor(status),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(status.displayName),
            ],
          ),
        );
      }).toList(),
    ).then((status) async {
      if (status != null) {
        await _updateTask(ref, task, {'status': _mapStatusToServer(status)});
      }
    });
  }

  // 显示优先级菜单
  void _showPriorityMenu(BuildContext context, WidgetRef ref, Task task) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(100, 100, 100, 100),
      items: TaskPriority.values.map((priority) {
        return PopupMenuItem(
          value: priority,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getPriorityColor(priority),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(priority.displayName),
            ],
          ),
        );
      }).toList(),
    ).then((priority) async {
      if (priority != null) {
        await _updateTask(ref, task, {'priority': _mapPriorityToServer(priority)});
      }
    });
  }

  // 更新任务的通用方法
  Future<void> _updateTask(WidgetRef ref, Task task, Map<String, dynamic> data) async {
    try {
      // 确保包含所有必需字段，提供默认值
      final updateData = {
        'projectsId': task.projectsId, // 使用正确的关系字段名
        'assignee': task.assignee.isNotEmpty ? task.assignee : 'unassigned', // 确保assignee不为空
        'startTime': task.startTime.toIso8601String().split('T')[0],
        'endTime': task.endTime.toIso8601String().split('T')[0],
        'title': task.title.isNotEmpty ? task.title : 'Untitled Task', // 确保title不为空
        'taskType': _mapTaskTypeToServer(task.taskType),
        'priority': _mapPriorityToServer(task.priority),
        'status': _mapStatusToServer(task.status),
        'description': task.description ?? '',
        'parentTaskId': task.parentTaskId ?? '',
        'subtaskIds': task.subtaskIds.join(','),
        'progress': task.progress,
        'icon': task.icon ?? '',
        'attachments': task.attachments.join(','),
        ...data, // 覆盖传入的数据
      };
      
      await ref.read(taskListProvider.notifier).updateTask(
        taskId: task.id,
        data: updateData,
        projectId: task.projectsId,
      );
    } catch (e) {
      // 显示错误提示
      final context = ref.context;
      if (context.mounted) {
        ErrorHandler.showErrorSnackBar(context, e);
      }
    }
  }

  // 状态到服务器值的映射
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

  // 优先级到服务器值的映射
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

  // 任务类型到服务器值的映射
  String _mapTaskTypeToServer(TaskType taskType) {
    switch (taskType) {
      case TaskType.task:
        return 'task';
      case TaskType.bug:
        return 'bug';
    }
  }
}
