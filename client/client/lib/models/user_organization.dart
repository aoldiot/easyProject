import 'package:flutter/material.dart';

class UserOrganization {
  final String id;
  final String userId;
  final String organizationId;
  final String role; // owner, admin, member, viewer
  final String? permissions;
  final DateTime joinedAt;
  final DateTime? lastActiveAt;
  final String? invitedBy;
  final bool isActive;
  final bool isPending;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // 关联的用户信息
  final String? userName;
  final String? userEmail;
  final String? userAvatar;

  const UserOrganization({
    required this.id,
    required this.userId,
    required this.organizationId,
    required this.role,
    this.permissions,
    required this.joinedAt,
    this.lastActiveAt,
    this.invitedBy,
    this.isActive = true,
    this.isPending = false,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
    this.userEmail,
    this.userAvatar,
  });

  UserOrganization copyWith({
    String? id,
    String? userId,
    String? organizationId,
    String? role,
    String? permissions,
    DateTime? joinedAt,
    DateTime? lastActiveAt,
    String? invitedBy,
    bool? isActive,
    bool? isPending,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userName,
    String? userEmail,
    String? userAvatar,
  }) {
    return UserOrganization(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      organizationId: organizationId ?? this.organizationId,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      joinedAt: joinedAt ?? this.joinedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      invitedBy: invitedBy ?? this.invitedBy,
      isActive: isActive ?? this.isActive,
      isPending: isPending ?? this.isPending,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userAvatar: userAvatar ?? this.userAvatar,
    );
  }

  // Create UserOrganization from Manifest API response
  factory UserOrganization.fromMap(Map<String, dynamic> data) {
    return UserOrganization(
      id: data['id'] ?? '',
      userId: data['users']?['id'] ?? data['usersId'] ?? '',
      organizationId: data['organizations']?['id'] ?? data['organizationsId'] ?? '',
      role: data['role'] ?? 'member',
      permissions: data['permissions'],
      joinedAt: data['joinedAt'] != null 
          ? DateTime.parse(data['joinedAt']) 
          : DateTime.now(),
      lastActiveAt: data['lastActiveAt'] != null 
          ? DateTime.parse(data['lastActiveAt']) 
          : null,
      invitedBy: data['invitedBy'],
      isActive: data['isActive'] ?? true,
      isPending: data['isPending'] ?? false,
      notes: null, // notes 字段在 manifest.yml 中不存在，设为 null
      createdAt: data['createdAt'] != null 
          ? DateTime.parse(data['createdAt']) 
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null 
          ? DateTime.parse(data['updatedAt']) 
          : DateTime.now(),
      userName: data['users']?['name'],
      userEmail: data['users']?['email'],
      userAvatar: data['users']?['avatar'],
    );
  }

  // Convert UserOrganization to Manifest API format
  Map<String, dynamic> toMap() {
    return {
      'usersId': userId,
      'organizationsId': organizationId,
      'role': role,
      'permissions': permissions,
      'invitedBy': invitedBy,
      'isActive': isActive,
      'isPending': isPending,
      'notes': notes,
    };
  }

  // 角色显示名称
  String get roleDisplayName {
    switch (role) {
      case 'owner':
        return '所有者';
      case 'admin':
        return '管理员';
      case 'member':
        return '成员';
      case 'viewer':
        return '访客';
      default:
        return '未知';
    }
  }

  // 角色颜色
  Color get roleColor {
    switch (role) {
      case 'owner':
        return const Color(0xFF8B5CF6); // 紫色
      case 'admin':
        return const Color(0xFF3B82F6); // 蓝色
      case 'member':
        return const Color(0xFF10B981); // 绿色
      case 'viewer':
        return const Color(0xFF6B7280); // 灰色
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  String toString() {
    return 'UserOrganization(id: $id, userId: $userId, organizationId: $organizationId, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserOrganization && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
