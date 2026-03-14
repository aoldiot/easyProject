import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/project_provider.dart';
import '../providers/navigation_provider.dart';
import '../models/project.dart';
import '../screens/project_detail_screen.dart';
import 'add_project_dialog.dart';
import 'edit_project_dialog.dart';

class ProjectManagementPage extends ConsumerWidget {
  const ProjectManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedType = ref.watch(selectedProjectTypeProvider);
    final searchKeyword = ref.watch(searchKeywordProvider);
    final status = ref.watch(filterStatusProvider);
    final priority = ref.watch(filterPriorityProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头部
          Row(
            children: [
              Text(
                '项目管理',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddProjectDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('新建项目'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 搜索和筛选（放在同一行）
          _buildSearchAndFilters(context, ref),
          const SizedBox(height: 24),

          // 项目列表
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final projectsAsync = ref.watch(projectProvider);
                
                return projectsAsync.when(
                  data: (projects) {
                    print('📊 Projects data received: ${projects.length} projects');
                    for (var project in projects) {
                      print('  - Project: ${project.name} (${project.id})');
                    }
                    
                    // 在这里获取过滤后的项目列表
                    final filteredProjects = ref.watch(filteredProjectsProvider);
                    print('🔍 Filtered projects: ${filteredProjects.length} projects');
                    
                    if (filteredProjects.isEmpty) {
                      print('⚠️ Filtered projects is empty');
                      if (projects.isEmpty) {
                        print('  → Showing empty state (no projects at all)');
                        return _buildEmptyState(context);
                      } else {
                        print('  → Showing no results state (filtered out)');
                        return _buildNoResultsState(context);
                      }
                    }
                    print('✅ Rendering project list with ${filteredProjects.length} projects');
                    return _buildProjectList(context, ref, filteredProjects);
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: colorScheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '加载项目失败',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          error.toString(),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref.refresh(projectProvider),
                          child: const Text('重试'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSearchAndFilters(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final searchKeyword = ref.watch(searchKeywordProvider);
    final status = ref.watch(filterStatusProvider);
    final priority = ref.watch(filterPriorityProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    if (isMobile) {
      // 移动端垂直布局
      return Column(
        children: [
          // 搜索框
          TextField(
            decoration: InputDecoration(
              hintText: '搜索项目名称或描述...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: colorScheme.surface,
            ),
            onChanged: (value) {
              ref.read(searchKeywordProvider.notifier).state = value;
            },
          ),
          const SizedBox(height: 12),
          
          // 筛选器行
          Row(
            children: [
              // 状态筛选
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: status,
                  decoration: InputDecoration(
                    labelText: '状态',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: colorScheme.surface,
                  ),
                  items: const [
                    DropdownMenuItem(value: '全部', child: Text('全部')),
                    DropdownMenuItem(value: '进行中', child: Text('进行中')),
                    DropdownMenuItem(value: '已完成', child: Text('已完成')),
                    DropdownMenuItem(value: '已暂停', child: Text('已暂停')),
                    DropdownMenuItem(value: '已归档', child: Text('已归档')),
                  ],
                  onChanged: (value) {
                    ref.read(filterStatusProvider.notifier).state = value ?? '全部';
                  },
                ),
              ),
              const SizedBox(width: 12),

              // 优先级筛选
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: priority,
                  decoration: InputDecoration(
                    labelText: '优先级',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: colorScheme.surface,
                  ),
                  items: const [
                    DropdownMenuItem(value: '全部', child: Text('全部')),
                    DropdownMenuItem(value: '低', child: Text('低')),
                    DropdownMenuItem(value: '中', child: Text('中')),
                    DropdownMenuItem(value: '高', child: Text('高')),
                    DropdownMenuItem(value: '紧急', child: Text('紧急')),
                  ],
                  onChanged: (value) {
                    ref.read(filterPriorityProvider.notifier).state = value ?? '全部';
                  },
                ),
              ),
            ],
          ),
        ],
      );
    }

    // 桌面端水平布局
    return Row(
      children: [
        // 搜索框
        Expanded(
          flex: 2,
          child: TextField(
            decoration: InputDecoration(
              hintText: '搜索项目名称或描述...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: colorScheme.surface,
            ),
            onChanged: (value) {
              ref.read(searchKeywordProvider.notifier).state = value;
            },
          ),
        ),
        const SizedBox(width: 16),

        // 状态筛选
        Expanded(
          child: DropdownButtonFormField<String>(
            value: status,
            decoration: InputDecoration(
              labelText: '状态',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: colorScheme.surface,
            ),
            items: const [
              DropdownMenuItem(value: '全部', child: Text('全部')),
              DropdownMenuItem(value: '进行中', child: Text('进行中')),
              DropdownMenuItem(value: '已完成', child: Text('已完成')),
              DropdownMenuItem(value: '已暂停', child: Text('已暂停')),
              DropdownMenuItem(value: '已归档', child: Text('已归档')),
            ],
            onChanged: (value) {
              ref.read(filterStatusProvider.notifier).state = value ?? '全部';
            },
          ),
        ),
        const SizedBox(width: 16),

        // 优先级筛选
        Expanded(
          child: DropdownButtonFormField<String>(
            value: priority,
            decoration: InputDecoration(
              labelText: '优先级',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: colorScheme.surface,
            ),
            items: const [
              DropdownMenuItem(value: '全部', child: Text('全部')),
              DropdownMenuItem(value: '低', child: Text('低')),
              DropdownMenuItem(value: '中', child: Text('中')),
              DropdownMenuItem(value: '高', child: Text('高')),
              DropdownMenuItem(value: '紧急', child: Text('紧急')),
            ],
            onChanged: (value) {
              ref.read(filterPriorityProvider.notifier).state = value ?? '全部';
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open_outlined,
            size: 64,
            color: colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            '暂无项目',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '点击"新建项目"开始创建您的第一个项目',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            '没有找到匹配的项目',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '请尝试调整搜索条件或筛选器',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectList(BuildContext context, WidgetRef ref, List<Project> projects) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          // 表头
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.surface.withOpacity(0.5),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      Text(
                        '名称',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.unfold_more,
                        size: 16,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '标识',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '所属',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Text(
                        '更新时间',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.unfold_more,
                        size: 16,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '操作',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 项目列表
          Expanded(
            child: ListView.builder(
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return _buildProjectListItem(context, ref, project);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectListItem(BuildContext context, WidgetRef ref, Project project) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        ref.read(selectedProjectProvider.notifier).state = project;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withOpacity(0.1),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            // 名称列
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  Icon(
                    Icons.folder_outlined,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (project.description != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            project.description!,
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurface.withOpacity(0.6),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(project.status),
                ],
              ),
            ),
            // 标识列
            Expanded(
              flex: 2,
              child: Text(
                _generateProjectIdentifier(project.name),
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            // 所属列
            Expanded(
              flex: 2,
              child: Text(
                '组织',
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.8),
                ),
              ),
            ),
            // 更新时间列
            Expanded(
              flex: 2,
              child: Text(
                _formatDateTime(project.updateTime),
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ),
            // 操作列
            Expanded(
              flex: 1,
              child: _buildActionButtons(context, ref, project, colorScheme),
            ),
          ],
        ),
      ),
    );
  }


  String _generateProjectIdentifier(String projectName) {
    if (projectName.isEmpty) {
      return 'N/A';
    }
    
    // 如果项目名称只有1个字符
    if (projectName.length == 1) {
      return projectName.toUpperCase();
    }
    
    // 如果项目名称只有2个字符
    if (projectName.length == 2) {
      return projectName.toUpperCase();
    }
    
    // 如果项目名称有3个或更多字符，取前3个字符
    return projectName.substring(0, 3).toUpperCase();
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String displayText;
    switch (status) {
      case 'todo':
        color = Colors.grey;
        displayText = '待办';
        break;
      case 'inProgress':
        color = Colors.blue;
        displayText = '进行中';
        break;
      case 'done':
        color = Colors.green;
        displayText = '已完成';
        break;
      case 'blocked':
        color = Colors.red;
        displayText = '已阻塞';
        break;
      case 'cancelled':
        color = Colors.orange;
        displayText = '已取消';
        break;
      case 'closed':
        color = Colors.grey;
        displayText = '已关闭';
        break;
      default:
        color = Colors.grey;
        displayText = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }


  Widget _buildActionButtons(BuildContext context, WidgetRef ref, Project project, ColorScheme colorScheme) {
    return Row(
      children: [
        // 编辑按钮
        IconButton(
          onPressed: () => _showEditProjectDialog(context, project),
          icon: Icon(
            Icons.edit,
            size: 18,
            color: colorScheme.primary,
          ),
          tooltip: '编辑项目',
          constraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),
        ),
        // 更多操作按钮
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            size: 18,
            color: colorScheme.onSurface.withOpacity(0.6),
          ),
          tooltip: '更多操作',
          onSelected: (value) {
            switch (value) {
              case 'delete':
                _showDeleteConfirmDialog(context, ref, project);
                break;
              case 'duplicate':
                _duplicateProject(context, ref, project);
                break;
              case 'archive':
                _archiveProject(context, ref, project);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'duplicate',
              child: Row(
                children: [
                  Icon(Icons.copy, size: 16),
                  SizedBox(width: 8),
                  Text('复制项目'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'archive',
              child: Row(
                children: [
                  Icon(Icons.archive, size: 16),
                  SizedBox(width: 8),
                  Text('归档项目'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 16, color: Colors.red),
                  SizedBox(width: 8),
                  Text('删除项目', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showEditProjectDialog(BuildContext context, Project project) {
    showDialog(
      context: context,
      builder: (context) => EditProjectDialog(project: project),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, WidgetRef ref, Project project) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除项目"${project.name}"吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref.read(projectProvider.notifier).deleteProject(project.id);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('项目删除成功')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('删除失败: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _duplicateProject(BuildContext context, WidgetRef ref, Project project) {
    // TODO: 实现复制项目功能
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('复制项目功能待实现')),
    );
  }

  void _archiveProject(BuildContext context, WidgetRef ref, Project project) async {
    try {
      final archivedProject = project.copyWith(
        status: '已归档',
        updateTime: DateTime.now(),
      );
      await ref.read(projectProvider.notifier).updateProject(archivedProject);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('项目已归档')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('归档失败: $e')),
        );
      }
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}天前';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}小时前';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}分钟前';
    } else {
      return '刚刚';
    }
  }

  void _showAddProjectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddProjectDialog(),
    );
  }
}