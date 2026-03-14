import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_organization.dart';
import '../services/manifest_service.dart';
import 'auth_provider.dart';
import 'organization_provider.dart';

// 成员列表状态管理
final memberListProvider = StateNotifierProvider<MemberListNotifier, AsyncValue<List<UserOrganization>>>((ref) {
  return MemberListNotifier(ref);
});

class MemberListNotifier extends StateNotifier<AsyncValue<List<UserOrganization>>> {
  MemberListNotifier(this.ref) : super(const AsyncValue.data([]));

  final Ref ref;
  final ManifestService _manifestService = ManifestService();

  // 加载组织成员
  Future<void> loadMembers() async {
    try {
      final selectedOrganization = ref.read(selectedOrganizationProvider);
      if (selectedOrganization == null) {
        print('⚠️ No selected organization, skipping member load');
        state = const AsyncValue.data([]);
        return;
      }

      print('📡 Loading members for organization: ${selectedOrganization.id}');
      state = const AsyncValue.loading();
      
      final response = await _manifestService.getOrganizationMembers(selectedOrganization.id);
      print('🔍 API response: $response');
      
      final members = (response['data'] as List)
          .map((data) {
            print('🔍 Parsing member data: $data');
            final member = UserOrganization.fromMap(data);
            print('✅ Parsed member: ${member.userName} (${member.role})');
            return member;
          })
          .toList();
      
      print('✅ Loaded ${members.length} members for organization ${selectedOrganization.id}');
      state = AsyncValue.data(members);
    } catch (e, st) {
      print('❌ Error loading members: $e');
      state = AsyncValue.error(e, st);
    }
  }

  // 添加成员到组织
  Future<void> addMember({
    required String userId,
    required String role,
    required String token,
  }) async {
    try {
      final selectedOrganization = ref.read(selectedOrganizationProvider);
      if (selectedOrganization == null) {
        throw Exception('未选择组织');
      }

      print('📝 Adding member: $userId to organization: ${selectedOrganization.id}');
      
      final data = {
        'usersId': userId,
        'organizationsId': selectedOrganization.id,
        'role': role,
        'permissions': 'read', // 默认权限
        'isActive': true,
        'isPending': false,
      };
      
      await _manifestService.createUserOrganization(data, token: token);
      
      // 重新加载成员列表
      await loadMembers();
    } catch (e, st) {
      print('❌ Add member failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  // 更新成员角色
  Future<void> updateMemberRole({
    required String memberId,
    required String role,
    required String token,
  }) async {
    try {
      print('📝 Updating member role: $memberId to $role');
      
      final data = {
        'role': role,
      };
      
      await _manifestService.updateUserOrganization(memberId, data, token: token);
      
      // 重新加载成员列表
      await loadMembers();
    } catch (e, st) {
      print('❌ Update member role failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  // 移除成员
  Future<void> removeMember({
    required String memberId,
    required String token,
  }) async {
    try {
      print('🗑️ Removing member: $memberId');
      
      await _manifestService.deleteUserOrganization(memberId, token: token);
      
      // 重新加载成员列表
      await loadMembers();
    } catch (e, st) {
      print('❌ Remove member failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
