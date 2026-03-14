import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/error_handler.dart';
import 'gantt_chart.dart';
import 'task_list_view.dart';
import 'edit_task_dialog.dart';
import 'create_task_dialog.dart';
import 'task_detail_dialog.dart';

class SplitGanttBoard extends ConsumerWidget {
  final List<Task> tasks;
  final Function(Task)? onTaskSelected;

  const SplitGanttBoard({
    super.key,
    required this.tasks,
    this.onTaskSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedTaskId = ref.watch(selectedTaskIdProvider);
    final hierarchicalTasks = ref.watch(flattenedTasksProvider);
    final columnWidths = ref.watch(columnWidthsProvider);
    
    print('📊 SplitGanttBoard rendering with ${hierarchicalTasks.length} hierarchical tasks');
    
    // Calculate date range for Gantt chart
    final orderedTasks = hierarchicalTasks.map((h) => h.task).toList();
    print('📊 Ordered tasks count: ${orderedTasks.length}');
    
    final dateRange = _calculateDateRange(orderedTasks);
    final ganttConfig = GanttConfig(
      startDate: dateRange.start,
      endDate: dateRange.end,
      dayWidth: 30.0,
      rowHeight: 40.0,
    );

    // Setup scroll synchronization
    _setupScrollSynchronization(ref);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Left side - Task list (fixed position)
          _buildTaskListSection(context, ref, hierarchicalTasks, columnWidths, colorScheme),
          
          // Resize handle
          _buildResizeHandle(context, ref, colorScheme),
          
          // Right side - Gantt chart (scrollable)
          Expanded(
            child: _buildGanttSection(context, ref, orderedTasks, ganttConfig, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskListSection(
    BuildContext context,
    WidgetRef ref,
    List<HierarchicalTask> hierarchicalTasks,
    List<double> columnWidths,
    ColorScheme colorScheme,
  ) {
    final taskListWidth = ref.watch(taskListWidthProvider);
    
    return Container(
      width: taskListWidth,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          right: BorderSide(
            color: colorScheme.outline.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Task list header
          _buildTaskListHeader(context, ref, columnWidths, colorScheme),
          
          // Task list content with horizontal scroll
          Expanded(
            child: _buildTaskListContent(context, ref, hierarchicalTasks, columnWidths, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskListHeader(BuildContext context, WidgetRef ref, List<double> columnWidths, ColorScheme colorScheme) {
    final columnTitles = ['编号', '标题', '负责人', '开始时间', '结束时间'];
    
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          // Prevent header from handling scroll notifications to avoid conflicts
          return false;
        },
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          controller: ref.watch(taskListHeaderScrollControllerProvider),
          physics: const NeverScrollableScrollPhysics(), // Disable direct scrolling on header
          child: SizedBox(
            width: _calculateTaskListWidth(columnWidths),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Space for collapse/expand button to match content rows
                  const SizedBox(width: 24),
                  
                  for (int i = 0; i < columnTitles.length && i < columnWidths.length; i++) ...[
                    SizedBox(
                      width: columnWidths[i],
                      child: Text(
                        columnTitles[i],
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (i < columnTitles.length - 1)
                      _buildColumnResizer(context, ref, i, colorScheme),
                  ],
                  
                  // Action column
                  const SizedBox(width: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskListContent(
    BuildContext context,
    WidgetRef ref,
    List<HierarchicalTask> hierarchicalTasks,
    List<double> columnWidths,
    ColorScheme colorScheme,
  ) {
    if (hierarchicalTasks.isEmpty) {
      return _buildEmptyState(context, colorScheme);
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // When content scrolls, sync the header scroll position
        if (notification is ScrollUpdateNotification) {
          final headerController = ref.read(taskListHeaderScrollControllerProvider);
          if (headerController.hasClients) {
            // Use post frame callback to avoid setState during build
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (headerController.hasClients) {
                headerController.jumpTo(notification.metrics.pixels);
              }
            });
          }
        }
        return true;
      },
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        controller: ref.watch(taskListScrollControllerProvider),
        child: SizedBox(
          width: _calculateTaskListWidth(columnWidths),
          child: ListView.builder(
            controller: ref.watch(taskListVerticalScrollControllerProvider),
            itemCount: hierarchicalTasks.length,
            itemBuilder: (context, index) {
              final hierarchicalTask = hierarchicalTasks[index];
              return _buildTaskListItem(context, ref, hierarchicalTask, columnWidths, colorScheme);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTaskListItem(
    BuildContext context,
    WidgetRef ref,
    HierarchicalTask hierarchicalTask,
    List<double> columnWidths,
    ColorScheme colorScheme,
  ) {
    final task = hierarchicalTask.task;
    final level = hierarchicalTask.level;
    final hasChildren = hierarchicalTask.hasChildren;
    final selectedTaskId = ref.watch(selectedTaskIdProvider);
    final isSelected = selectedTaskId == task.id;
    final collapseState = ref.watch(taskCollapseStateProvider);
    final isCollapsed = collapseState[task.id] ?? false;

    return Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        decoration: BoxDecoration(
          color: isSelected 
            ? colorScheme.primary.withOpacity(0.1)
            : null,
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Collapse/expand button for tasks with children (no indentation)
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
              const SizedBox(width: 24),
            ],
            
            // Task ID (clickable for selection)
            SizedBox(
              width: columnWidths[0],
              child: GestureDetector(
                onTap: () {
                  ref.read(selectedTaskIdProvider.notifier).state = task.id;
                  onTaskSelected?.call(task);
                },
                child: _buildTaskIdDisplay(hierarchicalTask, colorScheme),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // Task title with integrated status and priority
            SizedBox(
              width: columnWidths[1],
              child: Row(
                children: [
                  if (task.icon != null) ...[
                    Text(task.icon!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _buildTitleWithStatusPriority(context, ref, task, level, colorScheme),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: IconButton(
                      icon: const Icon(Icons.add, size: 12),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => CreateTaskDialog(
                            projectId: task.projectsId,
                            parentTaskId: task.id,
                          ),
                        );
                      },
                      tooltip: '添加子任务',
                      iconSize: 12,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(width: 24, height: 24),
                    ),
                  ),
                ],
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // Assignee
            SizedBox(
              width: columnWidths[2],
              child: _buildEditableAssignee(context, ref, task, colorScheme),
            ),
            _buildColumnDivider(colorScheme),
            
            // Start time
            SizedBox(
              width: columnWidths[3],
              child: _buildEditableDate(context, ref, task, 'start', colorScheme),
            ),
            _buildColumnDivider(colorScheme),
            
            // End time
            SizedBox(
              width: columnWidths[4],
              child: _buildEditableDate(context, ref, task, 'end', colorScheme),
            ),
            
            // Action buttons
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

  Widget _buildGanttSection(
    BuildContext context,
    WidgetRef ref,
    List<Task> tasks,
    GanttConfig config,
    ColorScheme colorScheme,
  ) {
    return GanttChart(
      tasks: tasks,
      config: config,
      onTaskSelected: onTaskSelected,
    );
  }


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

  Widget _buildEmptyState(BuildContext context, ColorScheme colorScheme) {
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

  double _calculateTaskListWidth(List<double> columnWidths) {
    // Sum all column widths
    double totalWidth = 0;
    for (double width in columnWidths) {
      totalWidth += width;
    }
    
    // Add space for:
    // - 24px for collapse/expand button space
    // - 8px for each column divider (columnWidths.length - 1 dividers)
    // - 40px for action column
    // - 32px for padding (16px on each side)
    final dividerWidth = (columnWidths.length - 1) * 8.0;
    return 24 + totalWidth + dividerWidth + 40 + 32;
  }

  ({DateTime start, DateTime end}) _calculateDateRange(List<Task> tasks) {
    if (tasks.isEmpty) {
      final now = DateTime.now();
      return (start: now.subtract(const Duration(days: 30)), end: now.add(const Duration(days: 30)));
    }

    DateTime? earliestStart;
    DateTime? latestEnd;

    for (final task in tasks) {
      if (earliestStart == null || task.startTime.isBefore(earliestStart)) {
        earliestStart = task.startTime;
      }
      if (latestEnd == null || task.endTime.isAfter(latestEnd)) {
        latestEnd = task.endTime;
      }
    }

    // Start from the earliest task start time (no padding before)
    // Add 7 days padding after the latest task end time
    final start = earliestStart!;
    final end = latestEnd!.add(const Duration(days: 7));

    return (start: start, end: end);
  }

  String _formatDate(DateTime date) {
    return '${date.month}月${date.day}日';
  }

  Widget _buildTaskIdDisplay(HierarchicalTask hierarchicalTask, ColorScheme colorScheme) {
    final hierarchicalNumber = hierarchicalTask.hierarchicalNumber;
    
    return Text(
      hierarchicalNumber,
      style: TextStyle(
        color: colorScheme.onSurface.withOpacity(0.7),
        fontFamily: 'monospace',
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildAssigneeDisplay(Task task, ColorScheme colorScheme) {
    return Row(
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
                    task.assignee.isNotEmpty ? userName[0] : '?',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    task.assignee.isEmpty ? '未分配' : userName,
                    style: TextStyle(
                      color: task.assignee.isEmpty 
                        ? colorScheme.onSurface.withOpacity(0.4)
                        : colorScheme.onSurface.withOpacity(0.7),
                      fontSize: 12,
                      fontStyle: task.assignee.isEmpty ? FontStyle.italic : FontStyle.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildPriorityDisplay(Task task, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _getPriorityColor(task.priority).withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: _getPriorityColor(task.priority).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        task.priority.displayName,
        style: TextStyle(
          color: _getPriorityColor(task.priority),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildStatusDisplay(Task task, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _getStatusColor(task.status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: _getStatusColor(task.status).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        task.status.displayName,
        style: TextStyle(
          color: _getStatusColor(task.status),
          fontSize: 10,
          fontWeight: FontWeight.w500,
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

  void _handleTaskAction(BuildContext context, WidgetRef ref, Task task, String action) {
    switch (action) {
      case 'edit':
        showDialog(
          context: context,
          builder: (context) => EditTaskDialog(task: task),
        );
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


  Widget _buildResizeHandle(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    return GestureDetector(
      onPanUpdate: (details) {
        final currentWidth = ref.read(taskListWidthProvider);
        // 获取屏幕宽度来计算合理的限制范围
        final screenWidth = MediaQuery.of(context).size.width;
        final minWidth = screenWidth * 0.2; // 最小20%
        final maxWidth = screenWidth * 0.8; // 最大80%
        final newWidth = (currentWidth + details.delta.dx).clamp(minWidth, maxWidth);
        ref.read(taskListWidthProvider.notifier).state = newWidth;
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        child: Container(
          width: 8,
          decoration: BoxDecoration(
            color: colorScheme.outline.withOpacity(0.2),
            border: Border(
              left: BorderSide(
                color: colorScheme.outline.withOpacity(0.3),
                width: 1,
              ),
              right: BorderSide(
                color: colorScheme.outline.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
          child: Center(
            child: Container(
              width: 2,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.outline.withOpacity(0.5),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setupScrollSynchronization(WidgetRef ref) {
    // Setup vertical scroll synchronization between task list and gantt chart
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taskListController = ref.read(taskListVerticalScrollControllerProvider);
      final ganttController = ref.read(ganttVerticalScrollControllerProvider);
      
      // Sync gantt chart when task list scrolls
      taskListController.addListener(() {
        if (taskListController.hasClients && ganttController.hasClients) {
          if (ganttController.offset != taskListController.offset) {
            ganttController.jumpTo(taskListController.offset);
          }
        }
      });
      
      // Sync task list when gantt chart scrolls
      ganttController.addListener(() {
        if (ganttController.hasClients && taskListController.hasClients) {
          if (taskListController.offset != ganttController.offset) {
            taskListController.jumpTo(ganttController.offset);
          }
        }
      });
    });
  }

  // 紧凑型优先级标签
  Widget _buildCompactPriorityChip(TaskPriority priority) {
    return Container(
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
    );
  }

  // 紧凑型状态标签
  Widget _buildCompactStatusChip(TaskStatus status) {
    return Container(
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
    );
  }

  // 构建融合了状态和优先级的标题区域
  Widget _buildTitleWithStatusPriority(BuildContext context, WidgetRef ref, Task task, int level, ColorScheme colorScheme) {
    final editingTask = ref.watch(editingTaskProvider);
    final editingField = ref.watch(editingFieldProvider);
    final isTitleEditing = editingTask == task.id && editingField == 'title';

    // 计算缩进距离，每个层级缩进20像素
    final indentWidth = level * 20.0;

    if (isTitleEditing) {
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

    return Padding(
      padding: EdgeInsets.only(left: indentWidth),
      child: Row(
        children: [
          // 任务标题（可点击编辑和查看详情）
          Expanded(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  // 单击打开任务详情页面
                  showDialog(
                    context: context,
                    builder: (context) => TaskDetailDialog(task: task),
                  );
                },
                onDoubleTap: () {
                  ref.read(editingTaskProvider.notifier).state = task.id;
                  ref.read(editingFieldProvider.notifier).state = 'title';
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.transparent),
                  ),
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
          ),
          const SizedBox(width: 8),
          // 优先级标签（可点击编辑）
          _buildClickablePriorityChip(context, ref, task, colorScheme),
          const SizedBox(width: 4),
          // 状态标签（可点击编辑）
          _buildClickableStatusChip(context, ref, task, colorScheme),
        ],
      ),
    );
  }

  // 可点击的优先级标签
  Widget _buildClickablePriorityChip(BuildContext context, WidgetRef ref, Task task, ColorScheme colorScheme) {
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
      child: _buildCompactPriorityChip(task.priority),
    );
  }

  // 可点击的状态标签
  Widget _buildClickableStatusChip(BuildContext context, WidgetRef ref, Task task, ColorScheme colorScheme) {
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
      child: _buildCompactStatusChip(task.status),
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
                  return CircleAvatar(
                    radius: 12,
                    backgroundColor: colorScheme.primary.withOpacity(0.1),
                    child: Text(
                      task.assignee.isNotEmpty ? userName[0] : '?',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Consumer(
                    builder: (context, ref, child) {
                      final userName = ref.watch(userNameProvider(task.assignee));
                      return Text(
                        task.assignee.isEmpty ? '点击设置负责人' : userName,
                        style: TextStyle(
                          color: task.assignee.isEmpty 
                            ? colorScheme.onSurface.withOpacity(0.4)
                            : colorScheme.onSurface.withOpacity(0.7),
                          fontSize: 12,
                          fontStyle: task.assignee.isEmpty ? FontStyle.italic : FontStyle.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ),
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

  // 构建状态标签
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

  // 构建优先级标签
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

  // 更新任务的通用方法
  Future<void> _updateTask(WidgetRef ref, Task task, Map<String, dynamic> data) async {
    try {
      // 确保包含所有必需字段，提供默认值
      final updateData = {
        'projectsId': task.projectsId,
        'assignee': task.assignee.isNotEmpty ? task.assignee : 'unassigned',
        'startTime': task.startTime.toIso8601String().split('T')[0],
        'endTime': task.endTime.toIso8601String().split('T')[0],
        'title': task.title.isNotEmpty ? task.title : 'Untitled Task',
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

// Critical path provider
final criticalPathProvider = StateProvider<bool>((ref) => false);

// Task list scroll controllers - using StateProvider to maintain single instance
final taskListScrollControllerProvider = StateProvider<ScrollController>((ref) {
  return ScrollController();
});

final taskListHeaderScrollControllerProvider = StateProvider<ScrollController>((ref) {
  return ScrollController();
});

// Vertical scroll controller for synchronization
final taskListVerticalScrollControllerProvider = StateProvider<ScrollController>((ref) {
  return ScrollController();
});

final ganttVerticalScrollControllerProvider = StateProvider<ScrollController>((ref) {
  return ScrollController();
});

// Task list width provider - 默认占屏幕宽度的50%
final taskListWidthProvider = StateProvider<double>((ref) {
  // 获取屏幕宽度，默认为1200px（适合大多数屏幕）
  final screenWidth = WidgetsBinding.instance.platformDispatcher.views.first.physicalSize.width / 
                     WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
  return screenWidth * 0.5; // 50% of screen width
});
