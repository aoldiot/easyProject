import '../models/project.dart';
import '../models/task.dart';
import '../models/points_formula.dart';
import '../services/points_formula_service.dart';
import '../services/manifest_service.dart';

// 成员积分数据模型
class MemberPoints {
  final String memberId;
  final String memberName;
  final int totalTasks;
  final int completedTasks;
  final int delayedTasks;
  final double delayedHours;
  final double taskQualityScore;
  final double collaborationScore;
  final int calculatedPoints;
  final String? formulaUsed;
  final DateTime? lastCalculated;

  const MemberPoints({
    required this.memberId,
    required this.memberName,
    required this.totalTasks,
    required this.completedTasks,
    required this.delayedTasks,
    required this.delayedHours,
    required this.taskQualityScore,
    required this.collaborationScore,
    required this.calculatedPoints,
    this.formulaUsed,
    this.lastCalculated,
  });

  factory MemberPoints.fromJson(Map<String, dynamic> json) {
    return MemberPoints(
      memberId: json['memberId'],
      memberName: json['memberName'],
      totalTasks: json['totalTasks'],
      completedTasks: json['completedTasks'],
      delayedTasks: json['delayedTasks'],
      delayedHours: json['delayedHours'].toDouble(),
      taskQualityScore: json['taskQualityScore'].toDouble(),
      collaborationScore: json['collaborationScore'].toDouble(),
      calculatedPoints: json['calculatedPoints'],
      formulaUsed: json['formulaUsed'],
      lastCalculated: json['lastCalculated'] != null 
          ? DateTime.parse(json['lastCalculated']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'memberId': memberId,
      'memberName': memberName,
      'totalTasks': totalTasks,
      'completedTasks': completedTasks,
      'delayedTasks': delayedTasks,
      'delayedHours': delayedHours,
      'taskQualityScore': taskQualityScore,
      'collaborationScore': collaborationScore,
      'calculatedPoints': calculatedPoints,
      'formulaUsed': formulaUsed,
      'lastCalculated': lastCalculated?.toIso8601String(),
    };
  }

  // 从数据库文档创建 MemberPoints
  factory MemberPoints.fromDocument(Map<String, dynamic> doc) {
    return MemberPoints(
      memberId: doc['memberId'],
      memberName: doc['memberName'] ?? '未知用户',
      totalTasks: doc['totalTasks'] ?? 0,
      completedTasks: doc['completedTasks'] ?? 0,
      delayedTasks: doc['delayedTasks'] ?? 0,
      delayedHours: (doc['delayedHours'] ?? 0.0).toDouble(),
      taskQualityScore: (doc['taskQualityScore'] ?? 0.0).toDouble(),
      collaborationScore: (doc['collaborationScore'] ?? 0.0).toDouble(),
      calculatedPoints: doc['totalPoints'] ?? 0,
      formulaUsed: doc['formulaUsed'],
      lastCalculated: doc['lastCalculated'] != null 
          ? DateTime.parse(doc['lastCalculated']) 
          : null,
    );
  }

  // 转换为数据库文档
  Map<String, dynamic> toDocument(String projectId) {
    return {
      'projectId': projectId,
      'memberId': memberId,
      'memberName': memberName,
      'totalPoints': calculatedPoints,
      'totalTasks': totalTasks,
      'completedTasks': completedTasks,
      'delayedTasks': delayedTasks,
      'delayedHours': delayedHours,
      'taskQualityScore': taskQualityScore,
      'collaborationScore': collaborationScore,
      'formulaUsed': formulaUsed,
      'lastCalculated': DateTime.now().toIso8601String(),
      'tenantId': 'default_tenant', // TODO: 使用实际的租户ID
    };
  }
}

// 积分计算服务
class PointsCalculationService {
  final ManifestService _manifestService;
  final PointsFormulaService _pointsFormulaService;

  PointsCalculationService({
    required ManifestService manifestService,
    required PointsFormulaService pointsFormulaService,
  }) : _manifestService = manifestService,
       _pointsFormulaService = pointsFormulaService;

  // 计算项目成员的积分
  Future<List<MemberPoints>> calculateProjectMemberPoints(String projectId) async {
    try {
      print('📊 开始计算项目积分 - 项目ID: $projectId');
      
      // 1. 获取项目信息（包含积分公式关联数据）
      final projects = await _manifestService.getProjects(
        queryParams: {'relations': 'pointsFormulas'}
      );
      final projectData = projects.firstWhere((p) => p['id'] == projectId);
      final project = Project.fromMap(projectData);
      print('📊 项目信息: ${project.name} (成员数: ${project.members.length})');
      
      if (project.pointsFormulaId != null) {
        print('📊 项目绑定积分公式ID: ${project.pointsFormulaId}');
      } else {
        print('📊 项目未绑定积分公式，将使用默认计算方式');
      }

      // 2. 获取项目绑定的积分公式
      PointsFormula? formula;
      if (project.pointsFormulaId != null) {
        try {
          formula = await _pointsFormulaService.getFormulaById(project.pointsFormulaId!);
          print('📊 成功获取积分公式: ${formula.name}');
        } catch (e) {
          print('📊 获取积分公式失败: $e');
        }
      }

      // 3. 获取项目任务
      final tasks = await _manifestService.getTasksByProject(projectId);
      print('📊 项目任务数: ${tasks.length}');

      // 4. 获取项目成员
      final members = await _getProjectMembers(project);
      print('📊 项目成员数: ${members.length}');

      // 5. 计算每个成员的积分
      List<MemberPoints> memberPointsList = [];
      for (final member in members) {
        print('📊 计算成员积分: ${member['name']} (${member['id']})');
        final memberPoints = await _calculateMemberPoints(member, tasks, formula);
        memberPointsList.add(memberPoints);
        print('📊 成员积分结果: ${memberPoints.calculatedPoints}分 (完成任务: ${memberPoints.completedTasks}/${memberPoints.totalTasks})');
      }

      // 6. 按积分排序
      memberPointsList.sort((a, b) => b.calculatedPoints.compareTo(a.calculatedPoints));
      
      print('📊 积分计算完成，共${memberPointsList.length}名成员');
      if (memberPointsList.isNotEmpty) {
        final topMember = memberPointsList.first;
        print('📊 积分最高: ${topMember.memberName} (${topMember.calculatedPoints}分)');
      }

      return memberPointsList;
    } catch (e) {
      print('📊 ❌ 计算项目成员积分失败: $e');
      rethrow;
    }
  }

  // 获取项目成员
  Future<List<Map<String, dynamic>>> _getProjectMembers(Project project) async {
    try {
      List<Map<String, dynamic>> members = [];
      
      // 获取所有项目成员（包括项目责任人）
      Set<String> allMemberIds = <String>{};
      
      // 添加项目责任人
      if (project.projectLead != null && project.projectLead!.isNotEmpty) {
        allMemberIds.add(project.projectLead!);
      }
      
      // 添加项目成员
      allMemberIds.addAll(project.members);
      
      if (allMemberIds.isEmpty) {
        return members;
      }
      
      // 获取成员信息
      for (final memberId in allMemberIds) {
        try {
          final userData = await _manifestService.getUser(memberId);
          members.add({
            'id': memberId,
            'name': userData['name'] ?? '未知用户',
            'avatar': userData['avatar'] ?? 'U',
            'isProjectLead': memberId == project.projectLead,
          });
        } catch (e) {
          print('获取成员信息失败: $memberId, $e');
          // 添加默认成员信息
          members.add({
            'id': memberId,
            'name': '未知用户',
            'avatar': 'U',
            'isProjectLead': memberId == project.projectLead,
          });
        }
      }

      return members;
    } catch (e) {
      print('获取项目成员失败: $e');
      return [];
    }
  }

  // 计算单个成员的积分
  Future<MemberPoints> _calculateMemberPoints(
    Map<String, dynamic> member,
    List<Task> tasks,
    PointsFormula? formula,
  ) async {
    final memberId = member['id'] as String;
    final memberName = member['name'] as String;

    // 统计成员的任务数据 - 支持通过用户ID或用户名匹配
    final memberTasks = tasks.where((task) => 
      task.assignee == memberId || task.assignee == memberName
    ).toList();
    final completedTasks = memberTasks.where((task) => task.status == TaskStatus.completed).length;
    
    print('📊   任务统计: 总任务${memberTasks.length}个，已完成${completedTasks}个');
    
    // 修复延期任务判断逻辑：比较实际完成时间与计划结束时间
    final now = DateTime.now();
    final delayedTasks = memberTasks.where((task) => 
      task.status == TaskStatus.completed && 
      now.isAfter(task.endTime) // 当前时间超过了计划结束时间
    ).length;
    
    // 修复延期工时计算：计算超出计划时间的工时
    double delayedHours = 0.0;
    for (final task in memberTasks) {
      if (task.status == TaskStatus.completed && now.isAfter(task.endTime)) {
        // 计算延期的小时数：当前时间 - 计划结束时间
        final delayHours = now.difference(task.endTime).inHours.toDouble();
        delayedHours += delayHours > 0 ? delayHours : 0;
      }
    }

    // 计算任务质量评分（简化计算，基于完成率）
    final taskQualityScore = memberTasks.isNotEmpty 
        ? (completedTasks / memberTasks.length) * 100.0 
        : 0.0;

    // 计算协作评分（简化计算，基于任务数量）
    final collaborationScore = memberTasks.length * 10.0;

    // 使用积分公式计算积分
    int calculatedPoints = 0;
    String? formulaUsed;

    print('📊   延期任务: ${delayedTasks}个，延期工时: ${delayedHours.toStringAsFixed(1)}小时');
    print('📊   质量评分: ${taskQualityScore.toStringAsFixed(1)}，协作评分: ${collaborationScore.toStringAsFixed(1)}');

    if (formula != null && formula.isActive) {
      try {
        print('📊   使用积分公式: ${formula.name}');
        // 定义变量映射，供错误日志使用
        final variables = {
          'total_tasks': memberTasks.length,
          'completed_tasks': completedTasks,
          'delayed_tasks': delayedTasks,
          'delayed_hours': delayedHours,
          'task_quality_score': taskQualityScore,
          'collaboration_score': collaborationScore,
          // 同时支持中文变量名（向后兼容）
          '任务总数（个人）': memberTasks.length,
          '完成任务数（个人）': completedTasks,
          '延期任务数（个人）': delayedTasks,
          '延期工时（个人）': delayedHours,
          '任务质量评分（个人）': taskQualityScore,
          '协作评分（个人）': collaborationScore,
        };
        
        calculatedPoints = await _evaluateFormula(formula.formula, variables);
        formulaUsed = formula.name;
        
      } catch (e, stackTrace) {
        print('📊   ❌ 积分公式计算失败: $e');
        print('📊   ❌ 错误堆栈: $stackTrace');
        print('📊   ❌ 公式内容: ${formula.formula}');
        // variables 变量现在在作用域内
        final variables = {
          'total_tasks': memberTasks.length,
          'completed_tasks': completedTasks,
          'delayed_tasks': delayedTasks,
          'delayed_hours': delayedHours,
          'task_quality_score': taskQualityScore,
          'collaboration_score': collaborationScore,
          '任务总数（个人）': memberTasks.length,
          '完成任务数（个人）': completedTasks,
          '延期任务数（个人）': delayedTasks,
          '延期工时（个人）': delayedHours,
          '任务质量评分（个人）': taskQualityScore,
          '协作评分（个人）': collaborationScore,
        };
        print('📊   ❌ 变量值: $variables');
        print('📊   ⚠️  回退到默认计算方式');
        // 使用默认计算方式
        calculatedPoints = _calculateDefaultPoints(
          completedTasks,
          delayedTasks,
          taskQualityScore,
          collaborationScore,
        );
        print('📊   🔄 默认计算结果: $calculatedPoints');
      }
    } else {
      print('📊   使用默认积分计算方式');
      // 使用默认计算方式
      calculatedPoints = _calculateDefaultPoints(
        completedTasks,
        delayedTasks,
        taskQualityScore,
        collaborationScore,
      );
    }

    return MemberPoints(
      memberId: memberId,
      memberName: memberName,
      totalTasks: memberTasks.length,
      completedTasks: completedTasks,
      delayedTasks: delayedTasks,
      delayedHours: delayedHours,
      taskQualityScore: taskQualityScore,
      collaborationScore: collaborationScore,
      calculatedPoints: calculatedPoints,
      formulaUsed: formulaUsed,
      lastCalculated: DateTime.now(),
    );
  }

  // 评估积分公式
  Future<int> _evaluateFormula(String formula, Map<String, dynamic> variables) async {
    String expression = formula; // 在方法开始时定义，确保在 catch 块中可访问
    try {
      print('🔢 开始计算积分公式: $formula');
      print('🔢 变量值: $variables');
      
      // 按变量名长度排序，优先替换长变量名（避免部分匹配问题）
      final sortedKeys = variables.keys.toList()
        ..sort((a, b) => b.length.compareTo(a.length));
      
      // 替换变量
      for (final key in sortedKeys) {
        final value = variables[key];
        if (value is int || value is double) {
          final valueStr = value.toString();
          expression = expression.replaceAll(key, valueStr);
          print('🔢 替换变量 "$key" -> $valueStr');
        }
      }

      print('🔢 替换后的表达式: $expression');

      // 简单的数学表达式计算
      expression = expression.replaceAll(' ', '');
      
      // 验证表达式是否还包含未替换的变量
      if (RegExp(r'[a-zA-Z\u4e00-\u9fa5]').hasMatch(expression)) {
        print('⚠️ 表达式中仍包含未替换的变量: $expression');
        // 尝试移除未识别的字符，只保留数字和运算符
        expression = expression.replaceAll(RegExp(r'[^0-9+\-*/.()]'), '');
        print('🔢 清理后的表达式: $expression');
      }
      
      // 计算表达式（简化实现）
      double result = _calculateExpression(expression);
      
      print('🔢 计算结果: $result');
      return result.round();
    } catch (e, stackTrace) {
      print('❌ 公式计算错误: $e');
      print('❌ 错误堆栈: $stackTrace');
      print('❌ 原始公式: $formula');
      print('❌ 变量: $variables');
      print('❌ 当前表达式: $expression');
      // 重新抛出异常，让上层处理
      rethrow;
    }
  }

  // 简单的表达式计算
  double _calculateExpression(String expression) {
    try {
      print('🧮 开始计算表达式: $expression');
      
      // 🔧 修复：先移除所有空格，避免数字提取时的空格问题
      expression = expression.replaceAll(' ', '');
      print('🧮 移除空格后: $expression');
      
      // 如果表达式为空或只包含空白字符，返回0
      if (expression.trim().isEmpty) {
        print('⚠️ 表达式为空，返回0');
        return 0.0;
      }
      
      // 如果表达式只是一个数字，直接返回
      if (RegExp(r'^\d+(\.\d+)?$').hasMatch(expression)) {
        final result = double.parse(expression);
        print('🧮 单个数字: $result');
        return result;
      }
      
      // 处理乘法和除法（优先级更高）
      while (expression.contains('*') || expression.contains('/')) {
        final multIndex = expression.indexOf('*');
        final divIndex = expression.indexOf('/');
        
        int opIndex;
        if (multIndex == -1) {
          opIndex = divIndex;
        } else if (divIndex == -1) {
          opIndex = multIndex;
        } else {
          opIndex = multIndex < divIndex ? multIndex : divIndex;
        }
        
        final left = _extractLeftNumber(expression, opIndex);
        final right = _extractRightNumber(expression, opIndex);
        final operator = expression[opIndex];
        
        print('🧮 计算: $left $operator $right');
        
        double result;
        if (operator == '*') {
          result = left * right;
        } else {
          if (right == 0) {
            print('⚠️ 除零错误，返回0');
            return 0.0;
          }
          result = left / right;
        }
        
        // 计算左侧数字的起始位置
        int leftStart = opIndex - 1;
        while (leftStart >= 0 && (_isDigitOrDot(expression[leftStart]))) {
          leftStart--;
        }
        leftStart++;
        
        // 计算右侧数字的结束位置
        int rightEnd = opIndex + 1;
        while (rightEnd < expression.length && (_isDigitOrDot(expression[rightEnd]))) {
          rightEnd++;
        }
        
        expression = expression.replaceRange(leftStart, rightEnd, result.toString());
        print('🧮 中间结果: $expression');
      }
      
      // 处理加法和减法
      while (expression.contains('+') || expression.contains('-')) {
        // 跳过开头的负号
        int startIndex = 0;
        if (expression.startsWith('-')) {
          startIndex = 1;
        }
        
        final addIndex = expression.indexOf('+', startIndex);
        final subIndex = expression.indexOf('-', startIndex);
        
        int opIndex;
        if (addIndex == -1 && subIndex == -1) {
          break; // 没有更多运算符
        } else if (addIndex == -1) {
          opIndex = subIndex;
        } else if (subIndex == -1) {
          opIndex = addIndex;
        } else {
          opIndex = addIndex < subIndex ? addIndex : subIndex;
        }
        
        final left = _extractLeftNumber(expression, opIndex);
        final right = _extractRightNumber(expression, opIndex);
        final operator = expression[opIndex];
        
        print('🧮 计算: $left $operator $right');
        
        double result;
        if (operator == '+') {
          result = left + right;
        } else {
          result = left - right;
        }
        
        // 计算左侧数字的起始位置
        int leftStart = opIndex - 1;
        while (leftStart >= 0 && (_isDigitOrDot(expression[leftStart]))) {
          leftStart--;
        }
        leftStart++;
        
        // 计算右侧数字的结束位置
        int rightEnd = opIndex + 1;
        while (rightEnd < expression.length && (_isDigitOrDot(expression[rightEnd]))) {
          rightEnd++;
        }
        
        expression = expression.replaceRange(leftStart, rightEnd, result.toString());
        print('🧮 中间结果: $expression');
      }
      
      final finalResult = double.parse(expression);
      print('🧮 最终结果: $finalResult');
      return finalResult;
    } catch (e) {
      print('❌ 表达式计算失败: $expression, 错误: $e');
      return 0.0;
    }
  }

  double _extractLeftNumber(String expression, int opIndex) {
    int start = opIndex - 1;
    while (start >= 0 && (_isDigit(expression[start]) || expression[start] == '.')) {
      start--;
    }
    try {
      return double.parse(expression.substring(start + 1, opIndex));
    } catch (e) {
      print('解析左侧数字失败: ${expression.substring(start + 1, opIndex)}, $e');
      return 0.0;
    }
  }

  double _extractRightNumber(String expression, int opIndex) {
    int end = opIndex + 1;
    while (end < expression.length && (_isDigit(expression[end]) || expression[end] == '.')) {
      end++;
    }
    try {
      return double.parse(expression.substring(opIndex + 1, end));
    } catch (e) {
      print('解析右侧数字失败: ${expression.substring(opIndex + 1, end)}, $e');
      return 0.0;
    }
  }

  bool _isDigit(String char) {
    return char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57;
  }

  bool _isDigitOrDot(String char) {
    return _isDigit(char) || char == '.';
  }

  // 默认积分计算方式
  int _calculateDefaultPoints(
    int completedTasks,
    int delayedTasks,
    double taskQualityScore,
    double collaborationScore,
  ) {
    // 基础积分：完成任务数 * 10
    int basePoints = completedTasks * 10;
    
    // 质量奖励：质量评分 * 2
    int qualityBonus = (taskQualityScore * 2).round();
    
    // 协作奖励：协作评分 * 0.5
    int collaborationBonus = (collaborationScore * 0.5).round();
    
    // 延期惩罚：延期任务数 * 5
    int delayPenalty = delayedTasks * 5;
    
    return basePoints + qualityBonus + collaborationBonus - delayPenalty;
  }
}
