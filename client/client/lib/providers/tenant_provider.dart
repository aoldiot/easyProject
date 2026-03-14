import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/manifest_service.dart';
import '../providers/auth_provider.dart';

// 当前用户ID Provider
final currentUserIdProvider = StateProvider<String?>((ref) => null);

// 当前用户默认租户ID Provider（等于用户ID）
final currentUserTenantIdProvider = StateProvider<String?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  return userId; // 用户默认租户ID等于用户ID
});

// 当前用户团队列表 Provider（已废弃 - 团队管理功能已移除）
final currentUserTeamsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  // 团队管理功能已移除，返回空列表
  return [];
});

// 当前用户可访问的团队ID列表 Provider（已废弃 - 团队管理功能已移除）
final currentUserTeamIdsProvider = Provider<List<String>>((ref) {
  // 团队管理功能已移除，返回空列表
  return [];
});
