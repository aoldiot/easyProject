import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/defect_provider.dart';
import '../providers/task_provider.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../widgets/create_defect_dialog.dart';
import '../widgets/edit_defect_dialog.dart';
import '../widgets/defect_detail_dialog.dart';
import '../utils/color_extension.dart';

class DefectManagementScreen extends ConsumerStatefulWidget {
  final Project project;
  
  const DefectManagementScreen({
    super.key,
    required this.project,
  });

  @override
  ConsumerState<DefectManagementScreen> createState() => _DefectManagementScreenState();
}

class _DefectManagementScreenState extends ConsumerState<DefectManagementScreen> {
  final ScrollController _headerScrollController = ScrollController();
  final ScrollController _contentScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    
    // 注意：缺陷数据加载现在由父组件 ProjectDetailScreen 在标签页切换时控制
    // 这里只设置滚动监听器
    
    // 监听表头滚动，同步到内容
    _headerScrollController.addListener(() {
      if (_contentScrollController.hasClients) {
        _contentScrollController.jumpTo(_headerScrollController.offset);
      }
    });
    
    // 监听内容滚动，同步到表头
    _contentScrollController.addListener(() {
      if (_headerScrollController.hasClients) {
        _headerScrollController.jumpTo(_contentScrollController.offset);
      }
    });
  }

  @override
  void dispose() {
    _headerScrollController.dispose();
    _contentScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      children: [
        // 工具栏
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
              // 搜索框
              SizedBox(
                width: 200,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: '搜索缺陷',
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
                    ref.read(defectSearchKeywordProvider.notifier).state = value;
                  },
                ),
              ),
              const SizedBox(width: 12),

              // 新建缺陷按钮
              ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => CreateDefectDialog(projectId: widget.project.id),
                  );
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text('新建缺陷'),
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
            ],
          ),
        ),
        
        // 缺陷列表
        Expanded(
          child: Consumer(
            builder: (context, ref, child) {
              final defectsAsync = ref.watch(defectListProvider);
              
              return defectsAsync.when(
                data: (defects) {
                  final filteredDefects = ref.watch(filteredDefectsProvider);
                  return _buildDefectList(context, ref, filteredDefects);
                },
                loading: () => Center(
                  child: CircularProgressIndicator(
                    color: colorScheme.primary,
                  ),
                ),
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
                        '加载缺陷失败',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDefectList(BuildContext context, WidgetRef ref, List<Task> defects) {
    final colorScheme = Theme.of(context).colorScheme;
    final columnWidths = ref.watch(defectColumnWidthsProvider);
    
    return LayoutBuilder(
      builder: (context, constraints) {
        // 计算可用宽度，减去工具栏高度
        final availableWidth = constraints.maxWidth;
        final availableHeight = constraints.maxHeight;
        final totalRequiredWidth = _calculateDefectListWidth(columnWidths);
        
        return Container(
          width: availableWidth,
          height: availableHeight,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border.all(
              color: colorScheme.outline.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // 缺陷列表表头
              _buildDefectListHeader(context, ref, columnWidths, colorScheme, totalRequiredWidth),
              
              // 缺陷列表内容 - 使用统一的滚动控制器
              Expanded(
                child: _buildDefectListContentWithScroll(context, ref, defects, columnWidths, colorScheme, totalRequiredWidth),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDefectListHeader(BuildContext context, WidgetRef ref, List<double> columnWidths, ColorScheme colorScheme, double totalRequiredWidth) {
    final columnTitles = ['缺陷编号', '标题', '类型', '状态', '优先级', '负责人', '开始时间', '结束时间', '进度', '操作'];
    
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          
          // 如果内容宽度小于可用宽度，则拉伸填充
          if (totalRequiredWidth < availableWidth) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  for (int i = 0; i < columnTitles.length && i < columnWidths.length; i++) ...[
                    Expanded(
                      flex: (columnWidths[i] * 100).round(),
                      child: Text(
                        columnTitles[i],
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (i < columnTitles.length - 1) // 不在最后一列后添加分隔符
                      _buildColumnResizer(context, ref, i, colorScheme),
                  ],
                ],
              ),
            );
          } else {
            // 如果内容宽度大于可用宽度，则使用水平滚动
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _headerScrollController,
              child: SizedBox(
                width: totalRequiredWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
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
                        if (i < columnTitles.length - 1) // 不在最后一列后添加分隔符
                          _buildColumnResizer(context, ref, i, colorScheme),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildDefectListContentWithScroll(BuildContext context, WidgetRef ref, List<Task> defects, List<double> columnWidths, ColorScheme colorScheme, double totalRequiredWidth) {
    if (defects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bug_report_outlined,
              size: 64,
              color: colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              '暂无缺陷',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '点击"新建缺陷"开始创建第一个缺陷',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.4),
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        
        // 如果内容宽度小于可用宽度，则拉伸填充
        if (totalRequiredWidth < availableWidth) {
          return ListView.builder(
            itemCount: defects.length,
            itemBuilder: (context, index) {
              final defect = defects[index];
              return _buildClickableDefectItem(context, ref, defect, columnWidths, colorScheme, availableWidth);
            },
          );
        } else {
          // 如果内容宽度大于可用宽度，则使用水平滚动
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: _contentScrollController,
            child: SizedBox(
              width: totalRequiredWidth,
              child: ListView.builder(
                itemCount: defects.length,
                itemBuilder: (context, index) {
                  final defect = defects[index];
                  return _buildClickableDefectItemFixed(context, ref, defect, columnWidths, colorScheme);
                },
              ),
            ),
          );
        }
      },
    );
  }

  Widget _buildDefectListContent(BuildContext context, WidgetRef ref, List<Task> defects, List<double> columnWidths, ColorScheme colorScheme) {
    if (defects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bug_report_outlined,
              size: 64,
              color: colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              '暂无缺陷',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '点击"新建缺陷"开始创建第一个缺陷',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.4),
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final totalRequiredWidth = _calculateDefectListWidth(columnWidths);
        
        // 如果内容宽度小于可用宽度，则拉伸填充
        if (totalRequiredWidth < availableWidth) {
          return ListView.builder(
            itemCount: defects.length,
            itemBuilder: (context, index) {
              final defect = defects[index];
              return _buildClickableDefectItem(context, ref, defect, columnWidths, colorScheme, availableWidth);
            },
          );
        } else {
          // 如果内容宽度大于可用宽度，则使用水平滚动
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: _contentScrollController,
            child: SizedBox(
              width: totalRequiredWidth,
              child: ListView.builder(
                itemCount: defects.length,
                itemBuilder: (context, index) {
                  final defect = defects[index];
                  return _buildClickableDefectItemFixed(context, ref, defect, columnWidths, colorScheme);
                },
              ),
            ),
          );
        }
      },
    );
  }

  Widget _buildDefectListItemExpanded(BuildContext context, WidgetRef ref, Task defect, List<double> columnWidths, ColorScheme colorScheme, double availableWidth) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // 缺陷编号
            Expanded(
              flex: (columnWidths[0] * 100).round(),
              child: Text(
                defect.id,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 标题
            Expanded(
              flex: (columnWidths[1] * 100).round(),
              child: Text(
                defect.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 类型
            Expanded(
              flex: (columnWidths[2] * 100).round(),
              child: _buildTypeChip(defect.taskType),
            ),
            _buildColumnDivider(colorScheme),
            
            // 状态
            Expanded(
              flex: (columnWidths[3] * 100).round(),
              child: _buildStatusChip(defect.status),
            ),
            _buildColumnDivider(colorScheme),
            
            // 优先级
            Expanded(
              flex: (columnWidths[4] * 100).round(),
              child: _buildPriorityChip(defect.priority),
            ),
            _buildColumnDivider(colorScheme),
            
            // 负责人
            Expanded(
              flex: (columnWidths[5] * 100).round(),
              child: Consumer(
                builder: (context, ref, child) {
                  final userName = ref.watch(userNameProvider(defect.assignee));
                  return Text(
                    userName,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 开始时间
            Expanded(
              flex: (columnWidths[6] * 100).round(),
              child: Text(
                _formatDate(defect.startTime),
                style: const TextStyle(fontSize: 12),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 结束时间
            Expanded(
              flex: (columnWidths[7] * 100).round(),
              child: Text(
                _formatDate(defect.endTime),
                style: const TextStyle(fontSize: 12),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 进度
            Expanded(
              flex: (columnWidths[8] * 100).round(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 60,
                    child: LinearProgressIndicator(
                      value: defect.progress / 100,
                      backgroundColor: colorScheme.outline.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        defect.progress >= 100 
                          ? Colors.green 
                          : colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${defect.progress}%', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 操作
            Expanded(
              flex: (columnWidths[9] * 100).round(),
              child: PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      showDialog(
                        context: context,
                        builder: (context) => EditDefectDialog(defect: defect),
                      );
                      break;
                    case 'delete':
                      _showDeleteConfirmation(context, ref, defect);
                      break;
                  }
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
                        Icon(Icons.delete, size: 16),
                        SizedBox(width: 8),
                        Text('删除'),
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

  Widget _buildDefectListItem(BuildContext context, WidgetRef ref, Task defect, List<double> columnWidths, ColorScheme colorScheme) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // 缺陷编号
            SizedBox(
              width: columnWidths[0],
              child: Text(
                defect.id,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 标题
            SizedBox(
              width: columnWidths[1],
              child: Text(
                defect.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 类型
            SizedBox(
              width: columnWidths[2],
              child: _buildTypeChip(defect.taskType),
            ),
            _buildColumnDivider(colorScheme),
            
            // 状态
            SizedBox(
              width: columnWidths[3],
              child: _buildStatusChip(defect.status),
            ),
            _buildColumnDivider(colorScheme),
            
            // 优先级
            SizedBox(
              width: columnWidths[4],
              child: _buildPriorityChip(defect.priority),
            ),
            _buildColumnDivider(colorScheme),
            
            // 负责人
            SizedBox(
              width: columnWidths[5],
              child: Consumer(
                builder: (context, ref, child) {
                  final userName = ref.watch(userNameProvider(defect.assignee));
                  return Text(
                    userName,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 开始时间
            SizedBox(
              width: columnWidths[6],
              child: Text(
                _formatDate(defect.startTime),
                style: const TextStyle(fontSize: 12),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 结束时间
            SizedBox(
              width: columnWidths[7],
              child: Text(
                _formatDate(defect.endTime),
                style: const TextStyle(fontSize: 12),
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 进度
            SizedBox(
              width: columnWidths[8],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 60,
                    child: LinearProgressIndicator(
                      value: defect.progress / 100,
                      backgroundColor: colorScheme.outline.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        defect.progress >= 100 
                          ? Colors.green 
                          : colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${defect.progress}%', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            _buildColumnDivider(colorScheme),
            
            // 操作
            SizedBox(
              width: columnWidths[9],
              child: PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      showDialog(
                        context: context,
                        builder: (context) => EditDefectDialog(defect: defect),
                      );
                      break;
                    case 'delete':
                      _showDeleteConfirmation(context, ref, defect);
                      break;
                  }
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
                        Icon(Icons.delete, size: 16),
                        SizedBox(width: 8),
                        Text('删除'),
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

  Widget _buildColumnDivider(ColorScheme colorScheme) {
    return Container(
      width: 8,
      height: 20,
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildColumnResizer(BuildContext context, WidgetRef ref, int columnIndex, ColorScheme colorScheme) {
    return GestureDetector(
      onPanUpdate: (details) {
        final columnWidths = ref.read(defectColumnWidthsProvider);
        final newWidths = List<double>.from(columnWidths);
        
        // 检查索引是否在有效范围内
        if (columnIndex >= 0 && columnIndex < newWidths.length) {
          // 调整当前列宽度
          newWidths[columnIndex] = (newWidths[columnIndex] + details.delta.dx).clamp(50.0, 400.0);
          
          ref.read(defectColumnWidthsProvider.notifier).state = newWidths;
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
              height: 12,
              decoration: BoxDecoration(
                color: colorScheme.outline.withOpacity(0.4),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _calculateDefectListWidth(List<double> columnWidths) {
    // 计算所有列宽的总和
    double totalWidth = 0;
    for (double width in columnWidths) {
      totalWidth += width;
    }
    
    // 添加分隔符的宽度 (每列之间8px)
    totalWidth += (columnWidths.length - 1) * 8;
    
    return totalWidth;
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Widget _buildStatusChip(TaskStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: status.colorHex.toColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: status.colorHex.toColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: status.colorHex.toColor(),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildPriorityChip(TaskPriority priority) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: priority.colorHex.toColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: priority.colorHex.toColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        priority.displayName,
        style: TextStyle(
          color: priority.colorHex.toColor(),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTypeChip(TaskType type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: type.colorHex.toColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: type.colorHex.toColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        type.displayName,
        style: TextStyle(
          color: type.colorHex.toColor(),
          fontSize: 12,
          fontWeight: FontWeight.w500,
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
              value: ref.watch(defectFilterStatusProvider),
              decoration: const InputDecoration(labelText: '状态'),
              items: [
                const DropdownMenuItem(value: null, child: Text('全部')),
                ...TaskStatus.values.map((status) => DropdownMenuItem(
                  value: status,
                  child: Text(status.displayName),
                )),
              ],
              onChanged: (value) {
                ref.read(defectFilterStatusProvider.notifier).state = value;
              },
            ),
            const SizedBox(height: 16),
            
            // 优先级筛选
            DropdownButtonFormField<TaskPriority?>(
              value: ref.watch(defectFilterPriorityProvider),
              decoration: const InputDecoration(labelText: '优先级'),
              items: [
                const DropdownMenuItem(value: null, child: Text('全部')),
                ...TaskPriority.values.map((priority) => DropdownMenuItem(
                  value: priority,
                  child: Text(priority.displayName),
                )),
              ],
              onChanged: (value) {
                ref.read(defectFilterPriorityProvider.notifier).state = value;
              },
            ),
            const SizedBox(height: 16),
            
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // 重置筛选
              ref.read(defectFilterStatusProvider.notifier).state = null;
              ref.read(defectFilterPriorityProvider.notifier).state = null;
              // Type filter removed since we only handle bugs now
              ref.read(defectFilterAssigneeProvider.notifier).state = null;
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
      ],
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, Task defect) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除缺陷"${defect.title}"吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(defectListProvider.notifier).deleteDefect(
                defectId: defect.id,
                projectId: defect.projectsId,
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  Widget _buildClickableDefectItem(BuildContext context, WidgetRef ref, Task defect, List<double> columnWidths, ColorScheme colorScheme, double availableWidth) {
    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => DefectDetailDialog(defect: defect),
        );
      },
      child: _buildDefectListItemExpanded(context, ref, defect, columnWidths, colorScheme, availableWidth),
    );
  }

  Widget _buildClickableDefectItemFixed(BuildContext context, WidgetRef ref, Task defect, List<double> columnWidths, ColorScheme colorScheme) {
    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => DefectDetailDialog(defect: defect),
        );
      },
      child: _buildDefectListItem(context, ref, defect, columnWidths, colorScheme),
    );
  }
}

