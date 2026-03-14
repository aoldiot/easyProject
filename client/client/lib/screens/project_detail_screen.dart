import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/task_provider.dart';
import '../providers/defect_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/points_formula_provider.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../widgets/create_task_dialog.dart';
import '../widgets/split_gantt_board.dart';
import '../widgets/gantt_chart.dart';
import 'project_points_screen.dart';
import 'defect_management_screen.dart';

class ProjectDetailScreen extends ConsumerStatefulWidget {
  final Project project;
  
  const ProjectDetailScreen({
    super.key,
    required this.project,
  });

  @override
  ConsumerState<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> {
  @override
  void initState() {
    super.initState();
    
    // 在initState中加载数据，确保只执行一次
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 设置项目ID
      ref.read(selectedProjectIdProvider.notifier).state = widget.project.id;
      
      // 根据当前选中的标签页加载对应数据
      final currentTab = ref.read(projectDetailTabProvider);
      _onTabChanged(ref, currentTab);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // 顶部菜单栏
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: colorScheme.outline.withOpacity(0.2),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // 返回按钮
              IconButton(
                onPressed: () {
                  ref.read(selectedProjectProvider.notifier).state = null; // 清空选中的项目，返回项目管理页面
                },
                icon: const Icon(Icons.arrow_back),
                tooltip: '返回项目管理',
              ),
              const SizedBox(width: 8),
              // 项目名称
              Text(
                widget.project.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 24),
              // 标签页
              _buildTabBar(context, ref),
              const Spacer(),
              // 更多菜单
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  // 处理菜单选择
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'export',
                    child: Row(
                      children: [
                        Icon(Icons.download, size: 16),
                        SizedBox(width: 8),
                        Text('导出'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings, size: 16),
                        SizedBox(width: 8),
                        Text('设置'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // 主要内容区域
        Expanded(
          child: _buildMainContent(context, ref),
        ),
      ],
    );
  }

  Widget _buildTaskActions(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    //工具栏
    return Row(
      children: [
        // 搜索框
        SizedBox(
          width: 200,
          child: TextField(
            decoration: InputDecoration(
              hintText: '搜索 (⌘+G)',
              prefixIcon: const Icon(Icons.search, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: colorScheme.primary),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              isDense: true,
            ),
            onChanged: (value) {
              ref.read(taskSearchKeywordProvider.notifier).state = value;
            },
          ),
        ),
        const SizedBox(width: 12),

         // 新建按钮
        ElevatedButton.icon(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => CreateTaskDialog(projectId: widget.project.id),
            );
          },
          icon: const Icon(Icons.add, size: 16),
          label: const Text('新建'),
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(width: 8),
        
        // 筛选按钮
        OutlinedButton.icon(
          onPressed: () {
            _showFilterDialog(context, ref);
          },
          icon: const Icon(Icons.filter_list, size: 16),
          label: const Text('筛选'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(width: 8),
        
        // 视图按钮
        OutlinedButton.icon(
          onPressed: () {
            _showViewMenu(context, ref);
          },
          icon: const Icon(Icons.view_module, size: 16),
          label: const Text('视图'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMainContent(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(projectDetailTabProvider);
    
    switch (selectedTab) {
      case 0: // 规划标签页
        return _buildPlanningTab(context, ref);
      case 1: // 积分标签页
        return ProjectPointsScreen(project: widget.project);
      case 2: // 缺陷标签页
        return DefectManagementScreen(project: widget.project);
      default:
        return _buildPlanningTab(context, ref);
    }
  }

  Widget _buildPlanningTab(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      children: [
        // 视图切换标签
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24),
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
             
              // 搜索框和操作按钮
              _buildTaskActions(context, ref, colorScheme),
              
              const Spacer(),
              
              // 甘特图工具栏
              _buildGanttToolbar(context, ref, colorScheme),
            ],
          ),
        ),
        
        // 主要内容区域 - 使用甘特图布局
        Expanded(
          child: Consumer(
            builder: (context, ref, child) {
              final tasks = ref.watch(filteredTasksProvider);
              return SplitGanttBoard(
                tasks: tasks,
                onTaskSelected: (task) {
                  // 任务选择回调
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedTab = ref.watch(projectDetailTabProvider);
    
    return Row(
      children: [
        _buildTab(context, ref, '规划', 0, selectedTab, colorScheme),
        const SizedBox(width: 8),
        _buildTab(context, ref, '积分', 1, selectedTab, colorScheme),
        const SizedBox(width: 8),
        _buildTab(context, ref, '缺陷', 2, selectedTab, colorScheme),
      ],
    );
  }

  Widget _buildTab(BuildContext context, WidgetRef ref, String title, int tabIndex, int selectedTab, ColorScheme colorScheme) {
    final isSelected = selectedTab == tabIndex;
    
    return GestureDetector(
      onTap: () {
        ref.read(projectDetailTabProvider.notifier).state = tabIndex;
        _onTabChanged(ref, tabIndex);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: isSelected ? Border.all(color: colorScheme.primary.withOpacity(0.3)) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              tabIndex == 0 ? Icons.timeline : 
              tabIndex == 1 ? Icons.stars : Icons.bug_report,
              size: 16,
              color: isSelected ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.6),
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }


  void _showFilterDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('筛选条件'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 状态筛选
            DropdownButtonFormField<TaskStatus?>(
              value: ref.watch(taskFilterStatusProvider),
              decoration: const InputDecoration(labelText: '状态'),
              items: [
                const DropdownMenuItem(value: null, child: Text('全部')),
                ...TaskStatus.values.map((status) => DropdownMenuItem(
                  value: status,
                  child: Text(status.displayName),
                )),
              ],
              onChanged: (value) {
                ref.read(taskFilterStatusProvider.notifier).state = value;
              },
            ),
            const SizedBox(height: 16),
            
            // 优先级筛选
            DropdownButtonFormField<TaskPriority?>(
              value: ref.watch(taskFilterPriorityProvider),
              decoration: const InputDecoration(labelText: '优先级'),
              items: [
                const DropdownMenuItem(value: null, child: Text('全部')),
                ...TaskPriority.values.map((priority) => DropdownMenuItem(
                  value: priority,
                  child: Text(priority.displayName),
                )),
              ],
              onChanged: (value) {
                ref.read(taskFilterPriorityProvider.notifier).state = value;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // 重置筛选
              ref.read(taskFilterStatusProvider.notifier).state = null;
              ref.read(taskFilterPriorityProvider.notifier).state = null;
              ref.read(taskFilterAssigneeProvider.notifier).state = null;
            },
            child: const Text('重置'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _showViewMenu(BuildContext context, WidgetRef ref) {
    showMenu<String>(
      context: context,
      position: const RelativeRect.fromLTRB(100, 100, 0, 0),
      items: [
        const PopupMenuItem(
          value: 'list',
          child: Row(
            children: [
              Icon(Icons.list, size: 16),
              SizedBox(width: 8),
              Text('列表视图'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'kanban',
          child: Row(
            children: [
              Icon(Icons.view_kanban, size: 16),
              SizedBox(width: 8),
              Text('看板视图'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'calendar',
          child: Row(
            children: [
              Icon(Icons.calendar_today, size: 16),
              SizedBox(width: 8),
              Text('日历视图'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGanttToolbar(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    final timelineScale = ref.watch(timelineScaleProvider);
    final showCriticalPath = ref.watch(criticalPathProvider);
    
    return Row(
      children: [

        // 今天按钮
        TextButton.icon(
          onPressed: () {
            _scrollToToday(ref);
          },
          icon: const Icon(Icons.today, size: 16),
          label: const Text('今天'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        
        const SizedBox(width: 8),
        
        // 时间线比例下拉菜单
        DropdownButton<TimelineScale>(
          value: timelineScale,
          onChanged: (value) {
            if (value != null) {
              ref.read(timelineScaleProvider.notifier).state = value;
            }
          },
          items: TimelineScale.values.map((scale) {
            return DropdownMenuItem(
              value: scale,
              child: Text(scale.displayName),
            );
          }).toList(),
        ),
        
        const SizedBox(width: 8),
        
        // 缩放控制
        IconButton(
          onPressed: () => _zoomOut(ref),
          icon: const Icon(Icons.zoom_out, size: 16),
          tooltip: '缩小',
        ),
        IconButton(
          onPressed: () => _zoomIn(ref),
          icon: const Icon(Icons.zoom_in, size: 16),
          tooltip: '放大',
        ),
        
        const SizedBox(width: 8),
        
        // 全屏按钮
        IconButton(
          onPressed: () {
            // 全屏功能
          },
          icon: const Icon(Icons.fullscreen, size: 16),
          tooltip: '全屏',
        ),
      ],
    );
  }

  void _scrollToToday(WidgetRef ref) {
    final scrollController = ref.read(ganttScrollControllerProvider);
    // 计算今天的位置并滚动到该位置
    // 这需要根据实际的时间线来实现
  }

  void _zoomIn(WidgetRef ref) {
    // 实现放大功能
  }

  void _zoomOut(WidgetRef ref) {
    // 实现缩小功能
  }

  // 处理标签页切换时的数据重新加载
  void _onTabChanged(WidgetRef ref, int tabIndex) {
    switch (tabIndex) {
      case 0: // 规划标签页
        ref.read(taskListProvider.notifier).loadForProject(widget.project.id);
        break;
      case 1: // 积分标签页
        ref.read(pointsFormulasProvider.notifier).loadFormulas();
        // 刷新项目成员积分数据
        ref.invalidate(projectMemberPointsProvider(widget.project.id));
        break;
      case 2: // 缺陷标签页
        ref.read(defectListProvider.notifier).loadForProject(widget.project.id);
        break;
    }
  }
}
