import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/points_formula.dart';
import '../services/points_formula_service.dart';
import '../services/manifest_service.dart';
import '../services/points_calculation_service.dart';
import '../services/project_member_points_service.dart';

// 任务变量提供者
final taskVariablesProvider = Provider<List<TaskVariable>>((ref) => [
  const TaskVariable(
    id: 'total_tasks',
    name: '任务总数（个人）',
    description: '个人完成的任务总数',
    variableName: 'total_tasks',
    dataType: 'integer',
    icon: Icons.task,
  ),
  const TaskVariable(
    id: 'delayed_tasks',
    name: '延期任务数（个人）',
    description: '个人延期的任务数量',
    variableName: 'delayed_tasks',
    dataType: 'integer',
    icon: Icons.schedule,
  ),
  const TaskVariable(
    id: 'delayed_hours',
    name: '延期工时（个人）',
    description: '个人延期任务的工时总数',
    variableName: 'delayed_hours',
    dataType: 'decimal',
    icon: Icons.timer,
  ),
  const TaskVariable(
    id: 'completed_tasks',
    name: '完成任务数（个人）',
    description: '个人已完成的任务数量',
    variableName: 'completed_tasks',
    dataType: 'integer',
    icon: Icons.check_circle,
  ),
  const TaskVariable(
    id: 'task_quality_score',
    name: '任务质量评分（个人）',
    description: '个人任务完成质量的平均评分',
    variableName: 'task_quality_score',
    dataType: 'decimal',
    icon: Icons.star,
  ),
  const TaskVariable(
    id: 'collaboration_score',
    name: '协作评分（个人）',
    description: '个人协作能力的评分',
    variableName: 'collaboration_score',
    dataType: 'decimal',
    icon: Icons.people,
  ),
]);

// 积分公式服务提供者
final pointsFormulaServiceProvider = Provider<PointsFormulaService>((ref) {
  final manifestService = ref.watch(manifestServiceProvider);
  return PointsFormulaService(
    manifestService: manifestService,
  );
});

// 积分计算服务提供者
final pointsCalculationServiceProvider = Provider<PointsCalculationService>((ref) {
  final manifestService = ref.watch(manifestServiceProvider);
  final pointsFormulaService = ref.watch(pointsFormulaServiceProvider);
  return PointsCalculationService(
    manifestService: manifestService,
    pointsFormulaService: pointsFormulaService,
  );
});

// 项目成员积分服务提供者
final projectMemberPointsServiceProvider = Provider<ProjectMemberPointsService>((ref) {
  final manifestService = ref.watch(manifestServiceProvider);
  final pointsCalculationService = ref.watch(pointsCalculationServiceProvider);
  return ProjectMemberPointsService(
    manifestService: manifestService,
    pointsCalculationService: pointsCalculationService,
  );
});

// 积分公式提供者
final pointsFormulasProvider = StateNotifierProvider<PointsFormulasNotifier, List<PointsFormula>>((ref) {
  return PointsFormulasNotifier(ref.read(pointsFormulaServiceProvider));
});

// 积分公式统计数据
class PointsFormulaStats {
  final int totalFormulas;
  final int activeFormulas;
  final int inactiveFormulas;

  const PointsFormulaStats({
    required this.totalFormulas,
    required this.activeFormulas,
    required this.inactiveFormulas,
  });
}

// 积分公式统计数据提供者
final pointsFormulaStatsProvider = Provider<PointsFormulaStats>((ref) {
  final formulas = ref.watch(pointsFormulasProvider);
  
  final totalFormulas = formulas.length;
  final activeFormulas = formulas.where((f) => f.isActive).length;
  final inactiveFormulas = totalFormulas - activeFormulas;
  
  return PointsFormulaStats(
    totalFormulas: totalFormulas,
    activeFormulas: activeFormulas,
    inactiveFormulas: inactiveFormulas,
  );
});

// 积分公式状态管理
class PointsFormulasNotifier extends StateNotifier<List<PointsFormula>> {
  final PointsFormulaService _service;

  PointsFormulasNotifier(this._service) : super([]) {
    // 初始化时加载数据（不指定项目ID，加载所有公式）
    loadFormulas();
  }

  // 加载积分公式列表
  Future<void> loadFormulas() async {
    try {
      final formulas = await _service.getFormulas();
      state = formulas;
    } catch (e) {
      // 处理错误
      rethrow;
    }
  }

  // 创建积分公式
  Future<void> createFormula(PointsFormula formula) async {
    try {
      final createdFormula = await _service.createFormula(formula);
      state = [...state, createdFormula];
    } catch (e) {
      // 处理错误
      rethrow;
    }
  }

  // 更新积分公式
  Future<void> updateFormula(PointsFormula formula) async {
    try {
      final updatedFormula = await _service.updateFormula(formula);
      state = state.map((f) => f.id == formula.id ? updatedFormula : f).toList();
    } catch (e) {
      // 处理错误
      rethrow;
    }
  }

  // 删除积分公式
  Future<void> deleteFormula(String formulaId) async {
    try {
      await _service.deleteFormula(formulaId);
      state = state.where((f) => f.id != formulaId).toList();
    } catch (e) {
      // 处理错误
      rethrow;
    }
  }

  // 切换公式状态
  Future<void> toggleFormulaStatus(String formulaId) async {
    try {
      final formula = state.firstWhere((f) => f.id == formulaId);
      final updatedFormula = await _service.toggleFormulaStatus(formulaId, !formula.isActive);
      state = state.map((f) => f.id == formulaId ? updatedFormula : f).toList();
    } catch (e) {
      // 处理错误
      rethrow;
    }
  }
}

// 扩展PointsFormula类以支持copyWith方法
extension PointsFormulaExtension on PointsFormula {
  PointsFormula copyWith({
    String? id,
    String? name,
    String? description,
    String? formula,
    bool? isActive,
    String? userId,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PointsFormula(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      formula: formula ?? this.formula,
      isActive: isActive ?? this.isActive,
      usersId: userId ?? this.usersId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// 项目成员积分提供者
final projectMemberPointsProvider = FutureProvider.family<List<MemberPoints>, String>((ref, projectId) async {
  print('🔄 projectMemberPointsProvider: 开始获取项目成员积分数据 - 项目ID: $projectId');
  final projectMemberPointsService = ref.watch(projectMemberPointsServiceProvider);
  final result = await projectMemberPointsService.getOrCalculateProjectMemberPoints(projectId);
  print('🔄 projectMemberPointsProvider: 成功获取${result.length}名成员的积分数据');
  return result;
});
