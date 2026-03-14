# 甘特图任务规划页面实现

## 概述

本项目实现了任务列表规划页面，包含甘特图组件，实现了类似Excel冻结单元格的效果。左侧为任务列表（固定），右侧为甘特图（可水平滚动）。

## 主要功能

### 1. 冻结单元格效果
- **左侧任务列表**：固定在左侧位置，支持宽度调整和水平/垂直滚动
- **右侧甘特图**：水平滚动，与任务列表联动
- **固定布局**：任务列表始终固定在左侧，不会因宽度调整而脱离
- **滚动同步**：任务列表和甘特图的水平滚动位置保持同步
- **视觉分隔**：通过边框和背景色区分两个区域

### 2. 任务列表功能
- **层级结构**：支持父子任务关系，可展开/折叠
- **完整字段显示**：显示编号、标题、负责人、开始时间、结束时间、优先级、状态
- **水平滚动**：当字段超出容器宽度时，支持水平滚动查看所有字段
- **交互操作**：点击选择、添加子任务、编辑、删除
- **状态管理**：任务选择状态、折叠状态

### 3. 甘特图功能
- **时间轴**：显示日期范围，支持日/周/月视图
- **任务条**：根据开始和结束时间绘制任务条
- **进度显示**：任务条上显示完成进度
- **状态颜色**：不同任务状态使用不同颜色
- **选择高亮**：选中的任务在甘特图中高亮显示

### 4. 控制功能
- **关键路径**：开关显示关键路径
- **今天按钮**：快速定位到今天
- **时间尺度**：日/周/月视图切换
- **缩放控制**：放大/缩小时间轴
- **全屏模式**：全屏显示甘特图

### 5. 滚动功能
- **任务列表水平滚动**：当任务列表内容超出容器宽度时，支持水平滚动
- **甘特图水平滚动**：时间轴内容超出容器宽度时，支持水平滚动
- **滚动同步**：任务列表和甘特图的水平滚动位置自动同步
- **独立垂直滚动**：任务列表支持垂直滚动浏览所有任务

### 6. 布局调整功能
- **拖拽调整宽度**：任务列表宽度可以通过拖拽手柄调整
- **宽度限制**：任务列表宽度限制在200px-800px之间
- **视觉反馈**：拖拽手柄提供清晰的视觉指示和鼠标指针变化
- **实时调整**：拖拽过程中实时更新布局

## 技术实现

### 核心组件

#### 1. GanttChart (`lib/widgets/gantt_chart.dart`)
- 甘特图核心组件
- 时间轴渲染
- 任务条绘制
- 进度指示器
- 背景网格

#### 2. SplitGanttBoard (`lib/widgets/split_gantt_board.dart`)
- 冻结单元格布局
- 任务列表和甘特图组合
- 滚动控制
- 任务选择联动

#### 3. 状态管理
- `selectedTaskIdProvider`：选中的任务ID
- `timelineScaleProvider`：时间轴尺度
- `criticalPathProvider`：关键路径开关
- `ganttScrollControllerProvider`：甘特图滚动控制器

### 关键特性

#### 1. 固定布局结构
```dart
Row(
  children: [
    // 左侧任务列表（固定位置）
    _buildTaskListSection(context, ref, hierarchicalTasks, columnWidths, colorScheme),
    
    // 拖拽手柄（位于任务列表和甘特图之间）
    _buildResizeHandle(context, ref, colorScheme),
    
    // 右侧甘特图（可滚动）
    Expanded(
      child: _buildGanttSection(context, ref, tasks, ganttConfig, colorScheme),
    ),
  ],
)
```

#### 2. 任务列表固定实现
```dart
Widget _buildTaskListSection(BuildContext context, WidgetRef ref, List<HierarchicalTask> hierarchicalTasks, List<double> columnWidths, ColorScheme colorScheme) {
  final taskListWidth = ref.watch(taskListWidthProvider);
  
  return Container(
    width: taskListWidth, // 动态宽度，但位置固定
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
        _buildTaskListHeader(context, ref, columnWidths, colorScheme),
        Expanded(
          child: _buildTaskListContent(context, ref, hierarchicalTasks, columnWidths, colorScheme),
        ),
      ],
    ),
  );
}
```

#### 2. 任务选择联动
```dart
GestureDetector(
  onTap: () {
    ref.read(selectedTaskIdProvider.notifier).state = task.id;
    onTaskSelected?.call(task);
  },
  child: Container(
    decoration: BoxDecoration(
      color: isSelected 
        ? colorScheme.primary.withOpacity(0.1)
        : null,
    ),
    // ...
  ),
)
```

#### 3. 水平滚动
```dart
// 甘特图水平滚动
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  controller: ref.watch(ganttScrollControllerProvider),
  child: SizedBox(
    width: _calculateTotalWidth(),
    child: Column(
      children: tasks.map((task) => _buildTaskRow(...)).toList(),
    ),
  ),
)

// 任务列表水平滚动
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  controller: ref.watch(taskListScrollControllerProvider),
  child: SizedBox(
    width: _calculateTaskListWidth(columnWidths),
    child: ListView.builder(
      itemCount: hierarchicalTasks.length,
      itemBuilder: (context, index) => _buildTaskListItem(...),
    ),
  ),
)
```

#### 4. 滚动同步
```dart
void _setupScrollSynchronization(WidgetRef ref) {
  final taskListController = ref.read(taskListScrollControllerProvider);
  final ganttController = ref.read(ganttScrollControllerProvider);
  
  // 监听任务列表滚动变化并同步到甘特图
  taskListController.addListener(() {
    if (taskListController.hasClients && ganttController.hasClients) {
      final taskListOffset = taskListController.offset;
      ganttController.jumpTo(taskListOffset);
    }
  });
  
  // 监听甘特图滚动变化并同步到任务列表
  ganttController.addListener(() {
    if (ganttController.hasClients && taskListController.hasClients) {
      final ganttOffset = ganttController.offset;
      taskListController.jumpTo(ganttOffset);
    }
  });
}
```

#### 5. 拖拽调整宽度
```dart
// 任务列表宽度状态管理
final taskListWidthProvider = StateProvider<double>((ref) => 400.0);

// 拖拽手柄组件
Widget _buildResizeHandle(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
  return GestureDetector(
    onPanUpdate: (details) {
      final currentWidth = ref.read(taskListWidthProvider);
      final newWidth = (currentWidth + details.delta.dx).clamp(200.0, 800.0);
      ref.read(taskListWidthProvider.notifier).state = newWidth;
    },
    child: MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: Container(
        width: 8,
        decoration: BoxDecoration(
          color: colorScheme.outline.withOpacity(0.2),
          border: Border(
            left: BorderSide(color: colorScheme.outline.withOpacity(0.3), width: 1),
            right: BorderSide(color: colorScheme.outline.withOpacity(0.3), width: 1),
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
```

#### 6. 完整字段显示
```dart
// 任务列表头部 - 显示所有字段
Widget _buildTaskListHeader(BuildContext context, WidgetRef ref, List<double> columnWidths, ColorScheme colorScheme) {
  final columnTitles = ['编号', '标题', '负责人', '开始时间', '结束时间', '优先级', '状态'];
  
  return Container(
    height: 60,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: ref.watch(taskListScrollControllerProvider),
      child: SizedBox(
        width: _calculateTaskListWidth(columnWidths),
        child: Row(
          children: [
            for (int i = 0; i < columnTitles.length; i++) ...[
              SizedBox(
                width: columnWidths[i],
                child: Text(columnTitles[i], style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              if (i < columnTitles.length - 1) _buildColumnDivider(colorScheme),
            ],
            const SizedBox(width: 40), // Action column
          ],
        ),
      ),
    ),
  );
}

// 任务列表项 - 显示所有字段数据
Widget _buildTaskListItem(BuildContext context, WidgetRef ref, HierarchicalTask hierarchicalTask, List<double> columnWidths, ColorScheme colorScheme) {
  final task = hierarchicalTask.task;
  
  return Container(
    height: 40,
    child: Row(
      children: [
        // 编号
        SizedBox(width: columnWidths[0], child: _buildTaskIdDisplay(task, colorScheme)),
        _buildColumnDivider(colorScheme),
        
        // 标题
        SizedBox(width: columnWidths[1], child: _buildTitleDisplay(task, hierarchicalTask.level, colorScheme)),
        _buildColumnDivider(colorScheme),
        
        // 负责人
        SizedBox(width: columnWidths[2], child: _buildAssigneeDisplay(task, colorScheme)),
        _buildColumnDivider(colorScheme),
        
        // 开始时间
        SizedBox(width: columnWidths[3], child: _buildDateDisplay(task.startTime, colorScheme)),
        _buildColumnDivider(colorScheme),
        
        // 结束时间
        SizedBox(width: columnWidths[4], child: _buildDateDisplay(task.endTime, colorScheme)),
        _buildColumnDivider(colorScheme),
        
        // 优先级
        SizedBox(width: columnWidths[5], child: _buildPriorityDisplay(task, colorScheme)),
        _buildColumnDivider(colorScheme),
        
        // 状态
        SizedBox(width: columnWidths[6], child: _buildStatusDisplay(task, colorScheme)),
        
        // 操作按钮
        SizedBox(width: 40, child: _buildActionButtons(context, ref, task)),
      ],
    ),
  );
}
```

## 使用方式

### 1. 在项目详情页面中使用
```dart
Consumer(
  builder: (context, ref, child) {
    final tasks = ref.watch(filteredTasksProvider);
    return SplitGanttBoard(
      tasks: tasks,
      onTaskSelected: (task) {
        // 任务选择回调
        print('Selected task: ${task.title}');
      },
    );
  },
)
```

### 2. 配置甘特图参数
```dart
final ganttConfig = GanttConfig(
  startDate: dateRange.start,
  endDate: dateRange.end,
  dayWidth: 30.0,
  rowHeight: 40.0,
);
```

## 样式设计

### 1. 颜色方案
- **任务状态颜色**：
  - 待办：灰色
  - 进行中：蓝色
  - 已完成：绿色
  - 阻塞：红色
  - 已取消：浅灰色

### 2. 布局参数
- **任务行高**：40px
- **日期宽度**：30px
- **层级缩进**：20px/级
- **边框宽度**：1px

### 3. 交互反馈
- **悬停效果**：鼠标悬停时显示操作提示
- **选择高亮**：选中任务时背景色变化
- **状态指示**：不同状态使用不同颜色和图标

## 扩展功能

### 1. 可扩展的时间轴
- 支持自定义时间范围
- 支持不同时间尺度（日/周/月/年）
- 支持节假日和周末显示控制

### 2. 任务依赖关系
- 支持任务间的依赖关系显示
- 支持关键路径计算和显示
- 支持里程碑标记

### 3. 数据导出
- 支持导出为图片
- 支持导出为PDF
- 支持导出为Excel格式

## 性能优化

### 1. 虚拟滚动
- 大量任务时使用虚拟滚动
- 只渲染可见区域的任务

### 2. 缓存机制
- 缓存任务层级结构
- 缓存时间轴计算结果

### 3. 懒加载
- 按需加载任务详情
- 延迟渲染非关键组件

## 用户体验

### 1. 直观的时间管理
- 通过甘特图清晰看到项目时间线
- 任务条直观显示任务持续时间和进度

### 2. 高效的任务规划
- 左侧任务列表 + 右侧时间轴的双重视角
- 冻结单元格效果确保任务信息始终可见

### 3. 流畅的操作体验
- 任务列表和甘特图滚动位置自动同步
- 拖拽调整任务列表宽度，适应不同需求
- 水平滚动查看所有任务字段，信息完整展示
- 丰富的交互功能：选择、编辑、添加子任务等操作

### 4. 灵活的布局调整
- 任务列表固定在左侧，不会因宽度调整而脱离
- 拖拽手柄位于任务列表和甘特图之间，提供清晰的视觉指示
- 鼠标指针变化提供直观的操作反馈
- 宽度限制确保布局的合理性

## 注意事项

1. **数据一致性**：确保任务列表和甘特图数据同步
2. **性能考虑**：大量任务时注意渲染性能
3. **响应式设计**：适配不同屏幕尺寸
4. **无障碍支持**：提供键盘导航和屏幕阅读器支持
5. **拖拽体验**：确保拖拽手柄有足够的点击区域和视觉反馈
