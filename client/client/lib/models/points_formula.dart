import 'package:flutter/material.dart';

// 任务变量模型
class TaskVariable {
  final String id;
  final String name;
  final String description;
  final String variableName;
  final String dataType;
  final IconData icon;

  const TaskVariable({
    required this.id,
    required this.name,
    required this.description,
    required this.variableName,
    required this.dataType,
    required this.icon,
  });
}

// 积分公式模型
class PointsFormula {
  final String id;
  final String name;
  final String description;
  final String formula;
  final bool isActive;
  final String usersId; // 关联用户ID (Manifest自动生成的关系字段)
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PointsFormula({
    required this.id,
    required this.name,
    required this.description,
    required this.formula,
    required this.isActive,
    required this.usersId,
    required this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory PointsFormula.fromMap(Map<String, dynamic> map) {
    return PointsFormula(
      id: map['\$id'] ?? map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      formula: map['formula'] ?? '',
      isActive: map['isActive'] ?? true,
      usersId: map['usersId'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: map['createdAt'] != null ? DateTime.tryParse(map['createdAt']) : null,
      updatedAt: map['updatedAt'] != null ? DateTime.tryParse(map['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'description': description,
      'formula': formula,
      'isActive': isActive,
      'createdBy': createdBy,
    };
    
    // 只有在非空且有效时才添加关系字段
    if (usersId.isNotEmpty) {
      map['usersId'] = usersId;
    }
    
    // 只有在非空时才添加时间字段
    if (createdAt != null) {
      map['createdAt'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      map['updatedAt'] = updatedAt!.toIso8601String();
    }
    
    return map;
  }
}
