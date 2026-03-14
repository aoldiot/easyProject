import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/organization.dart';
import '../services/manifest_service.dart';
import 'auth_provider.dart';

// 当前选中的组织ID
final selectedOrganizationIdProvider = StateProvider<String?>((ref) => null);

// 组织列表状态管理
class OrganizationNotifier extends StateNotifier<AsyncValue<List<Organization>>> {
  OrganizationNotifier(this._manifestService, this.ref) : super(const AsyncValue.data(<Organization>[]));

  final ManifestService _manifestService;
  final Ref? ref;
  
  // 公开访问manifestService
  ManifestService get manifestService => _manifestService;

  Future<void> loadOrganizations() async {
    try {
      print('📡 Loading user organizations...');
      state = const AsyncValue.loading();
      
      // 获取当前用户ID
      final currentUserId = await _getCurrentUserId();
      if (currentUserId == null) {
        print('❌ No current user ID found');
        state = const AsyncValue.data(<Organization>[]);
        return;
      }
      
      // 获取用户所属的组织
      final organizationsData = await _manifestService.getUserOrganizations(currentUserId);
      final organizations = organizationsData.map((data) => Organization.fromMap(data)).toList();
      
      print('✅ Loaded ${organizations.length} user organizations');
      state = AsyncValue.data(organizations);
      
      // 设置默认组织（只有在ref可用时才执行）
      if (ref != null) {
        await _setDefaultOrganization(organizations);
      } else {
        print('⚠️ Ref不可用，跳过设置默认组织');
      }
    } catch (e, st) {
      print('❌ Error loading user organizations: $e');
      state = AsyncValue.error(e, st);
    }
  }

  // 设置默认组织
  Future<void> _setDefaultOrganization(List<Organization> organizations) async {
    try {
      // 检查ref是否可用
      if (ref == null) {
        print('⚠️ Ref不可用，跳过设置默认组织');
        return;
      }
      
      // 检查是否已经有选中的组织，如果有则不重新设置
      final currentSelectedId = ref!.read(selectedOrganizationIdProvider);
      if (currentSelectedId != null) {
        // 检查当前选中的组织是否还在列表中
        final isStillValid = organizations.any((org) => org.id == currentSelectedId);
        if (isStillValid) {
          print('✅ 当前选中的组织仍然有效，跳过重新设置');
          return;
        }
      }
      
      // 获取当前用户信息（只在需要时调用）
      final user = await _manifestService.getCurrentUser();
      final currentOrganizationId = user['currentOrganizationId'] as String?;
      
      if (currentOrganizationId != null && organizations.isNotEmpty) {
        // 检查用户设置的默认组织是否在用户所属的组织列表中
        final defaultOrg = organizations.firstWhere(
          (org) => org.id == currentOrganizationId,
          orElse: () => organizations.first, // 如果找不到，使用第一个组织
        );
        
        // 设置默认组织
        ref!.read(selectedOrganizationIdProvider.notifier).state = defaultOrg.id;
        print('✅ 设置默认组织: ${defaultOrg.name} (ID: ${defaultOrg.id})');
      } else if (organizations.isNotEmpty) {
        // 如果没有设置默认组织，使用第一个组织
        ref!.read(selectedOrganizationIdProvider.notifier).state = organizations.first.id;
        print('✅ 设置默认组织为第一个组织: ${organizations.first.name}');
      }
    } catch (e) {
      print('❌ 设置默认组织失败: $e');
      // 如果设置失败，至少选择第一个组织
      if (organizations.isNotEmpty && ref != null) {
        ref!.read(selectedOrganizationIdProvider.notifier).state = organizations.first.id;
      }
    }
  }

  // 获取当前用户ID的辅助方法
  Future<String?> _getCurrentUserId() async {
    try {
      // 尝试从本地存储获取用户信息
      final user = await _manifestService.getCurrentUser();
      return user['id'] as String?;
    } catch (e) {
      print('❌ Error getting current user ID: $e');
      return null;
    }
  }

  Future<void> createOrganization({
    required String name,
    String? description,
    required String userId,
    required String token,
  }) async {
    try {
      print('📝 Creating organization: $name');
      
      final data = {
        'name': name,
        'description': description,
        'isActive': true,
        'usersId': userId,
      };
      
      // 确保 usersId 不为空且是字符串
      if (userId.isEmpty) {
        throw Exception('用户ID不能为空');
      }
      
      print('🔍 发送给API的数据: $data');
      print('🔍 userId: $userId');
      print('🔍 userId 长度: ${userId.length}');
      print('🔍 userId 是否为空: ${userId.isEmpty}');
      print('🔍 token: ${token.isNotEmpty ? '已提供' : '未提供'}');
      
      // 验证必需字段
      if (name.trim().isEmpty) {
        throw Exception('组织名称不能为空');
      }
      if (userId.isEmpty) {
        throw Exception('用户ID不能为空');
      }
      if (token.isEmpty) {
        throw Exception('认证令牌不能为空');
      }
      
      await _manifestService.createOrganization(data, token: token);
      
      // 重新加载组织列表
      await loadOrganizations();
    } catch (e, st) {
      print('❌ Create organization failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateOrganization({
    required String organizationId,
    required String name,
    String? description,
    required String token,
  }) async {
    try {
      print('📝 Updating organization: $name');
      
      final data = {
        'name': name,
        'description': description,
      };
      
      await _manifestService.updateOrganization(organizationId, data, token: token);
      
      // 重新加载组织列表
      await loadOrganizations();
    } catch (e, st) {
      print('❌ Update organization failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteOrganization(String organizationId) async {
    try {
      print('🗑️ Deleting organization: $organizationId');
      
      await _manifestService.deleteOrganization(organizationId);
      
      // 重新加载组织列表
      await loadOrganizations();
    } catch (e, st) {
      print('❌ Delete organization failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final organizationListProvider = StateNotifierProvider<OrganizationNotifier, AsyncValue<List<Organization>>>((ref) {
  return OrganizationNotifier(ManifestService(), ref);
});

// 当前选中的组织
final selectedOrganizationProvider = Provider<Organization?>((ref) {
  final selectedId = ref.watch(selectedOrganizationIdProvider);
  final organizationsAsync = ref.watch(organizationListProvider);
  
  print('🔍 selectedOrganizationProvider: selectedId=$selectedId');
  print('🔍 selectedOrganizationProvider: organizationsAsync=$organizationsAsync');
  
  if (selectedId == null) {
    print('🔍 selectedOrganizationProvider: selectedId is null, returning null');
    return null;
  }
  
  return organizationsAsync.when(
    data: (organizations) {
      print('🔍 selectedOrganizationProvider: organizations count=${organizations.length}');
      final result = organizations.firstWhere(
        (org) => org.id == selectedId,
        orElse: () => organizations.isNotEmpty ? organizations.first : throw StateError('No organizations found'),
      );
      print('🔍 selectedOrganizationProvider: found organization=${result.name}');
      return result;
    },
    loading: () {
      print('🔍 selectedOrganizationProvider: loading, returning null');
      return null;
    },
    error: (_, __) {
      print('🔍 selectedOrganizationProvider: error, returning null');
      return null;
    },
  );
});

// 用户所属的组织列表
final userOrganizationsProvider = FutureProvider<List<Organization>>((ref) async {
  final authState = ref.watch(authProvider);
  final manifestService = ManifestService();
  
  if (authState.user == null) return [];
  
  try {
    // 获取用户所属的组织列表
    final organizationsData = await manifestService.getUserOrganizations(authState.user!['id'] as String);
    return organizationsData.map((data) => Organization.fromMap(data)).toList();
  } catch (e) {
    print('❌ Error loading user organizations: $e');
    return [];
  }
});
