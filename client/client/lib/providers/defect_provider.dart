import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../services/manifest_service.dart';
import 'task_provider.dart';

// 缺陷列表状态管理（从 Manifest API 加载）
class DefectNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  DefectNotifier(this._manifestService) : super(const AsyncValue.data(<Task>[]));

  final ManifestService _manifestService;

  Future<void> loadForProject(String projectId) async {
    try {
      state = const AsyncValue.loading();
      final defects = await _manifestService.getDefects(projectId: projectId);
      state = AsyncValue.data(defects);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createDefect({required Task defect, required String projectId, required String creatorId}) async {
    try {
      state = const AsyncValue.loading();
      
      // 创建缺陷（确保taskType为bug）
      final defectData = defect.toMap(creatorId: creatorId);
      defectData['taskType'] = 'bug';
      
      final createdDefect = await _manifestService.createTask(defectData);
      
      // 如果是子缺陷，需要更新父缺陷的subtaskIds
      if (defect.parentTaskId != null && defect.parentTaskId!.isNotEmpty) {
        try {
          // 获取父缺陷
          final parentDefect = await _manifestService.getTask(defect.parentTaskId!);
          
          // 更新父缺陷的subtaskIds
          final currentSubtaskIds = List<String>.from(parentDefect.subtaskIds);
          if (!currentSubtaskIds.contains(createdDefect.id)) {
            currentSubtaskIds.add(createdDefect.id);
            
            await _manifestService.updateTask(defect.parentTaskId!, {
              'subtaskIds': currentSubtaskIds.join(','),
            });
          }
        } catch (e) {
          // 如果更新父缺陷失败，记录错误但不影响缺陷创建
          print('Failed to update parent defect subtaskIds: $e');
        }
      }
      
      // 重新加载项目缺陷
      await loadForProject(projectId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateDefect({required String defectId, required Map<String, dynamic> data, required String projectId}) async {
    try {
      state = const AsyncValue.loading();
      await _manifestService.updateTask(defectId, data);
      await loadForProject(projectId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteDefect({required String defectId, required String projectId}) async {
    try {
      state = const AsyncValue.loading();
      await _manifestService.deleteTask(defectId);
      await loadForProject(projectId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final defectListProvider = StateNotifierProvider<DefectNotifier, AsyncValue<List<Task>>>((ref) {
  return DefectNotifier(ref.watch(manifestServiceProvider));
});

// 当前项目的缺陷列表
final projectDefectsProvider = Provider<List<Task>>((ref) {
  final projectId = ref.watch(selectedProjectIdProvider);
  final defectsAsync = ref.watch(defectListProvider);
  if (projectId == null) return <Task>[];
  return defectsAsync.when(
    data: (defects) => defects.where((d) => d.projectsId == projectId).toList(),
    loading: () => <Task>[],
    error: (_, __) => <Task>[],
  );
});

// 缺陷搜索关键词
final defectSearchKeywordProvider = StateProvider<String>((ref) => '');

// 缺陷筛选条件
final defectFilterStatusProvider = StateProvider<TaskStatus?>((ref) => null);
final defectFilterPriorityProvider = StateProvider<TaskPriority?>((ref) => null);
final defectFilterAssigneeProvider = StateProvider<String?>((ref) => null);

// 筛选后的缺陷列表
final filteredDefectsProvider = Provider<List<Task>>((ref) {
  final defects = ref.watch(projectDefectsProvider);
  final searchKeyword = ref.watch(defectSearchKeywordProvider);
  final status = ref.watch(defectFilterStatusProvider);
  final priority = ref.watch(defectFilterPriorityProvider);
  final assignee = ref.watch(defectFilterAssigneeProvider);

  List<Task> filteredDefects = defects;

  // 根据搜索关键词筛选
  if (searchKeyword.isNotEmpty) {
    filteredDefects = filteredDefects.where((defect) =>
        defect.title.toLowerCase().contains(searchKeyword.toLowerCase()) ||
        defect.description.toLowerCase().contains(searchKeyword.toLowerCase()) ||
        defect.assignee.toLowerCase().contains(searchKeyword.toLowerCase())
    ).toList();
  }

  // 根据状态筛选
  if (status != null) {
    filteredDefects = filteredDefects.where((defect) => defect.status == status).toList();
  }

  // 根据优先级筛选
  if (priority != null) {
    filteredDefects = filteredDefects.where((defect) => defect.priority == priority).toList();
  }

  // 根据负责人筛选
  if (assignee != null && assignee.isNotEmpty) {
    filteredDefects = filteredDefects.where((defect) => defect.assignee == assignee).toList();
  }

  return filteredDefects;
});

// 层级缺陷数据模型
class HierarchicalDefect {
  final Task defect;
  final List<HierarchicalDefect> children;
  final int level; // 层级深度，0为顶级缺陷
  final String hierarchicalNumber; // 多级编号，如 "1", "1.1", "1.1.1"

  const HierarchicalDefect({
    required this.defect,
    required this.children,
    required this.level,
    required this.hierarchicalNumber,
  });

  // 判断是否有子缺陷
  bool get hasChildren => children.isNotEmpty;
}

// 构建层级缺陷结构
List<HierarchicalDefect> buildDefectHierarchy(List<Task> defects) {
  final Map<String, Task> defectMap = {for (var defect in defects) defect.id: defect};
  final List<HierarchicalDefect> result = [];
  final Set<String> processed = {};

  // 递归构建子缺陷
  List<HierarchicalDefect> buildChildren(Task parent, int level, String parentNumber) {
    final List<HierarchicalDefect> children = [];
    int childIndex = 1;
    
    for (final childId in parent.subtaskIds) {
      final childDefect = defectMap[childId];
      if (childDefect != null && !processed.contains(childId)) {
        processed.add(childId);
        final childNumber = '$parentNumber.$childIndex';
        final grandChildren = buildChildren(childDefect, level + 1, childNumber);
        children.add(HierarchicalDefect(
          defect: childDefect,
          children: grandChildren,
          level: level,
          hierarchicalNumber: childNumber,
        ));
        childIndex++;
      }
    }
    return children;
  }

  // 找到所有顶级缺陷（没有父缺陷或父缺陷不存在的缺陷）
  int topLevelIndex = 1;
  for (final defect in defects) {
    final isTopLevel = defect.parentTaskId == null || 
                      defect.parentTaskId!.isEmpty || 
                      !defectMap.containsKey(defect.parentTaskId);
    
    if (isTopLevel && !processed.contains(defect.id)) {
      processed.add(defect.id);
      final topLevelNumber = topLevelIndex.toString();
      final children = buildChildren(defect, 1, topLevelNumber);
      result.add(HierarchicalDefect(
        defect: defect,
        children: children,
        level: 0,
        hierarchicalNumber: topLevelNumber,
      ));
      topLevelIndex++;
    }
  }

  return result;
}

// 层级缺陷提供者
final hierarchicalDefectsProvider = Provider<List<HierarchicalDefect>>((ref) {
  final defects = ref.watch(filteredDefectsProvider);
  final hierarchy = buildDefectHierarchy(defects);
  
  return hierarchy;
});

// 缺陷折叠状态管理
final defectCollapseStateProvider = StateProvider<Map<String, bool>>((ref) => {});

// 缺陷表格列宽状态提供者
final defectColumnWidthsProvider = StateProvider<List<double>>((ref) => [
  80.0,  // 缺陷编号列
  300.0, // 标题列
  100.0, // 类型列
  100.0, // 状态列
  100.0, // 优先级列
  120.0, // 负责人列
  120.0, // 开始时间列
  120.0, // 结束时间列
  150.0, // 进度列
  100.0, // 操作列
]);

// 扁平化层级缺陷（用于显示，考虑折叠状态）
final flattenedDefectsProvider = Provider<List<HierarchicalDefect>>((ref) {
  final hierarchicalDefects = ref.watch(hierarchicalDefectsProvider);
  final collapseState = ref.watch(defectCollapseStateProvider);

  List<HierarchicalDefect> flatten(List<HierarchicalDefect> defects) {
    final List<HierarchicalDefect> result = [];
    
    for (final hierarchicalDefect in defects) {
      result.add(hierarchicalDefect);
      
      // 如果缺陷没有折叠，则添加其子缺陷
      final isCollapsed = collapseState[hierarchicalDefect.defect.id] ?? false;
      if (!isCollapsed && hierarchicalDefect.hasChildren) {
        result.addAll(flatten(hierarchicalDefect.children));
      }
    }
    
    return result;
  }

  return flatten(hierarchicalDefects);
});
