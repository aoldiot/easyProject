import '../models/points_formula.dart';
import 'manifest_service.dart';

class PointsFormulaService {
  final ManifestService _manifestService;
  static const String _collectionId = 'points-formulas'; // 使用Manifest约定的集合名称

  PointsFormulaService({
    required ManifestService manifestService,
  }) : _manifestService = manifestService;

  // 创建积分公式
  Future<PointsFormula> createFormula(PointsFormula formula) async {
    try {
      final response = await _manifestService.createDocument(_collectionId, formula.toMap());
      return PointsFormula.fromMap(response);
    } catch (e) {
      throw Exception('Failed to create formula: $e');
    }
  }

  // 获取积分公式列表
  Future<List<PointsFormula>> getFormulas({
    bool? isActive,
    int limit = 25,
    int offset = 0,
  }) async {
    try {
      Map<String, String> queryParams = {};
      
      if (isActive != null) {
        queryParams['isActive_eq'] = isActive.toString();
      }
      
      queryParams['perPage'] = limit.toString();
      queryParams['page'] = ((offset ~/ limit) + 1).toString();

      final response = await _manifestService.getDocuments(_collectionId, queryParams: queryParams);
      final List<dynamic> formulasData = response['data'] ?? [];

      return formulasData.map((data) => PointsFormula.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to get formulas: $e');
    }
  }

  // 根据ID获取积分公式
  Future<PointsFormula> getFormulaById(String formulaId) async {
    try {
      final document = await _manifestService.getDocument(_collectionId, formulaId);
      return PointsFormula.fromMap(document);
    } catch (e) {
      throw Exception('Failed to get formula: $e');
    }
  }

  // 更新积分公式
  Future<PointsFormula> updateFormula(PointsFormula formula) async {
    try {
      final updatedData = formula.toMap();
      updatedData['updatedAt'] = DateTime.now().toIso8601String();

      final document = await _manifestService.updateDocument(
        _collectionId,
        formula.id,
        updatedData,
      );

      return PointsFormula.fromMap(document);
    } catch (e) {
      throw Exception('Failed to update formula: $e');
    }
  }

  // 删除积分公式
  Future<void> deleteFormula(String formulaId) async {
    try {
      await _manifestService.deleteDocument(_collectionId, formulaId);
    } catch (e) {
      throw Exception('Failed to delete formula: $e');
    }
  }

  // 切换公式状态
  Future<PointsFormula> toggleFormulaStatus(String formulaId, bool isActive) async {
    try {
      final document = await _manifestService.updateDocument(
        _collectionId,
        formulaId,
        {
          'isActive': isActive,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );

      return PointsFormula.fromMap(document);
    } catch (e) {
      throw Exception('Failed to toggle formula status: $e');
    }
  }

  // 批量创建积分公式
  Future<List<PointsFormula>> createFormulas(List<PointsFormula> formulas) async {
    try {
      final List<PointsFormula> createdFormulas = [];
      
      for (final formula in formulas) {
        final created = await createFormula(formula);
        createdFormulas.add(created);
      }
      
      return createdFormulas;
    } catch (e) {
      throw Exception('Failed to create formulas: $e');
    }
  }

  // 搜索积分公式
  Future<List<PointsFormula>> searchFormulas({
    String? searchTerm,
  }) async {
    try {
      Map<String, String> queryParams = {};
      
      if (searchTerm != null && searchTerm.isNotEmpty) {
        // 使用name字段进行模糊搜索
        queryParams['name_like'] = '%$searchTerm%';
      }

      final response = await _manifestService.getDocuments(_collectionId, queryParams: queryParams);
      final List<dynamic> formulasData = response['data'] ?? [];

      return formulasData.map((data) => PointsFormula.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to search formulas: $e');
    }
  }
}
