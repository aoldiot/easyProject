import '../models/project.dart';
import '../models/task.dart';
import '../models/points_formula.dart';
import '../services/manifest_service.dart';
import 'points_calculation_service.dart';

// 项目成员积分服务 - 实时计算版本
class ProjectMemberPointsService {
  final ManifestService _manifestService;
  final PointsCalculationService _pointsCalculationService;

  ProjectMemberPointsService({
    required ManifestService manifestService,
    required PointsCalculationService pointsCalculationService,
  }) : _manifestService = manifestService,
       _pointsCalculationService = pointsCalculationService;

  // 实时计算项目成员积分
  Future<List<MemberPoints>> getOrCalculateProjectMemberPoints(String projectId) async {
    try {
      print('🔄 ProjectMemberPointsService: 开始获取项目成员积分 - 项目ID: $projectId');
      // 直接实时计算积分，不保存到数据库
      final calculatedPoints = await _pointsCalculationService.calculateProjectMemberPoints(projectId);
      print('🔄 ProjectMemberPointsService: 积分计算完成，返回${calculatedPoints.length}名成员的积分数据');
      return calculatedPoints;
    } catch (e) {
      print('🔄 ❌ ProjectMemberPointsService: 实时计算项目成员积分失败: $e');
      rethrow;
    }
  }
}