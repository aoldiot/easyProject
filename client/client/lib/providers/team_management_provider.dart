import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/team_models.dart' as models;
import '../services/manifest_service.dart';

// 团队列表状态
class TeamListNotifier extends StateNotifier<AsyncValue<List<models.Team>>> {
  TeamListNotifier() : super(const AsyncValue.loading());

  final _manifestService = ManifestService();

  Future<void> loadTeams() async {
    try {
      state = const AsyncValue.loading();
      final response = await _manifestService.getTeams();
      final teamList = models.TeamList.fromMap(response);
      state = AsyncValue.data(teamList.teams);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> createTeam({
    required String name,
    String? description,
    List<String>? roles,
  }) async {
    try {
      final data = {
        'name': name,
        'description': description ?? '',
        'roles': roles ?? [],
      };
      await _manifestService.createTeam(data);
      // 重新加载团队列表
      await loadTeams();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deleteTeam(String teamId) async {
    try {
      await _manifestService.deleteTeam(teamId);
      // 重新加载团队列表
      await loadTeams();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

// 团队成员状态
class TeamMembersNotifier extends StateNotifier<AsyncValue<List<models.Membership>>> {
  TeamMembersNotifier() : super(const AsyncValue.loading());

  final _manifestService = ManifestService();

  Future<void> loadTeamMembers(String teamId) async {
    try {
      state = const AsyncValue.loading();
      final response = await _manifestService.getTeamMembers(teamId);
      final membersList = models.MembershipList.fromMap(response);
      state = AsyncValue.data(membersList.memberships);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> inviteMember({
    required String teamId,
    required String email,
    required String name,
    required List<String> roles,
    String? url,
  }) async {
    try {
      final data = {
        'teamId': teamId,
        'email': email,
        'name': name,
        'roles': roles,
        'url': url,
      };
      await _manifestService.inviteMember(data);
      // 重新加载团队成员列表
      await loadTeamMembers(teamId);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> inviteMemberByPhone({
    required String teamId,
    required String phone,
    required String name,
    required List<String> roles,
    String? url,
  }) async {
    try {
      final data = {
        'teamId': teamId,
        'phone': phone,
        'name': name,
        'roles': roles,
        'url': url,
      };
      await _manifestService.inviteMember(data);
      // 重新加载团队成员列表
      await loadTeamMembers(teamId);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> createUserAndAddToTeam({
    required String teamId,
    required String name,
    required String email,
    required String password,
    required List<String> roles,
    String? departmentId,
    String? role,
    String? url,
  }) async {
    try {
      final data = {
        'teamId': teamId,
        'name': name,
        'email': email,
        'password': password,
        'roles': roles,
        'departmentId': departmentId,
        'role': role,
        'url': url,
      };
      await _manifestService.inviteMember(data);
      // 重新加载团队成员列表
      await loadTeamMembers(teamId);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateMemberRole({
    required String teamId,
    required String membershipId,
    required List<String> roles,
  }) async {
    try {
      await _manifestService.updateMemberRole(teamId, membershipId, roles);
      // 重新加载团队成员列表
      await loadTeamMembers(teamId);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> removeMember({
    required String teamId,
    required String membershipId,
  }) async {
    try {
      await _manifestService.removeMember(teamId, membershipId);
      // 重新加载团队成员列表
      await loadTeamMembers(teamId);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

// Providers
final teamListProvider = StateNotifierProvider<TeamListNotifier, AsyncValue<List<models.Team>>>((ref) {
  return TeamListNotifier();
});

final teamMembersProvider = StateNotifierProvider.family<TeamMembersNotifier, AsyncValue<List<models.Membership>>, String>((ref, teamId) {
  return TeamMembersNotifier();
});
