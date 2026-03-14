import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/project.dart';
import '../services/manifest_service.dart';
import 'auth_provider.dart';

// 项目列表状态管理
class ProjectNotifier extends StateNotifier<AsyncValue<List<Project>>> {
  ProjectNotifier(this._manifestService) : super(const AsyncValue.loading()) {
    loadProjects();
  }

  final ManifestService _manifestService;

  @override
  void dispose() {
    super.dispose();
  }

  // 加载项目列表
  Future<void> loadProjects() async {
    try {
      state = const AsyncValue.loading();
      // 包含 pointsFormulas 关联数据
      final projectsData = await _manifestService.getProjects(
        queryParams: {'relations': 'pointsFormulas'}
      );
      
      // 安全地处理响应数据
      final List<Project> projects = projectsData
          .map((data) {
              try {
                return Project.fromMap(data);
              } catch (e) {
                return null;
              }
            })
            .where((project) => project != null)
            .cast<Project>()
            .toList();
      state = AsyncValue.data(projects);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // 创建项目
  Future<void> createProject(Project project) async {
    try {
      state = const AsyncValue.loading();
      await _manifestService.createProject(project.toMap());
      await loadProjects(); // 重新加载项目列表
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // 更新项目
  Future<void> updateProject(Project project) async {
    try {
      state = const AsyncValue.loading();
      await _manifestService.updateProject(project.id, project.toMap());
      await loadProjects(); // 重新加载项目列表
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // 删除项目
  Future<void> deleteProject(String projectId) async {
    try {
      state = const AsyncValue.loading();
      await _manifestService.deleteProject(projectId);
      await loadProjects(); // 重新加载项目列表
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final projectProvider = StateNotifierProvider.autoDispose<ProjectNotifier, AsyncValue<List<Project>>>((ref) {
  return ProjectNotifier(ManifestService());
});

// 当前选中的项目类型
final selectedProjectTypeProvider = StateProvider<String>((ref) => '全部项目');

// 搜索关键词
final searchKeywordProvider = StateProvider<String>((ref) => '');

// 筛选条件
final filterStatusProvider = StateProvider<String>((ref) => '全部');
final filterPriorityProvider = StateProvider<String>((ref) => '全部');

// 筛选后的项目列表
final filteredProjectsProvider = Provider.autoDispose<List<Project>>((ref) {
  final projectsAsync = ref.watch(projectProvider);
  final selectedType = ref.watch(selectedProjectTypeProvider);
  final searchKeyword = ref.watch(searchKeywordProvider);
  final status = ref.watch(filterStatusProvider);
  final priority = ref.watch(filterPriorityProvider);

  return projectsAsync.when(
    data: (projects) {
      // 确保 projects 是 List<Project> 类型
      if (projects is! List<Project>) {
        return <Project>[];
      }
      
      List<Project> filteredProjects = List<Project>.from(projects);

      // 根据项目类型筛选
      if (selectedType == '我参与的项目') {
        // 这里可以根据用户ID筛选用户参与的项目
        // 暂时返回所有项目
        filteredProjects = List<Project>.from(projects);
      }

      // 根据搜索关键词筛选
      if (searchKeyword.isNotEmpty) {
        filteredProjects = filteredProjects.where((Project project) =>
            project.name.toLowerCase().contains(searchKeyword.toLowerCase()) ||
            (project.description?.toLowerCase().contains(searchKeyword.toLowerCase()) ?? false)
        ).toList();
      }

      // 根据状态筛选
      if (status != '全部') {
        filteredProjects = filteredProjects.where((Project project) => project.status == status).toList();
      }

      // 根据优先级筛选
      if (priority != '全部') {
        filteredProjects = filteredProjects.where((Project project) => project.priority == priority).toList();
      }

      return filteredProjects;
    },
    loading: () {
      return <Project>[];
    },
    error: (error, _) {
      return <Project>[];
    },
  );
});

// 获取所有团队成员（用于项目负责人和成员选择）
final allTeamMembersProvider = FutureProvider<List<TeamMember>>((ref) async {
  final manifestService = ManifestService();
  final authState = ref.watch(authProvider);
  
  try {
    // 获取用户列表
    final users = await manifestService.getUsers();
    List<TeamMember> allMembers = [];
    
    for (final userData in users) {
      try {
        allMembers.add(TeamMember(
          id: userData['id'],
          name: userData['name'],
          email: userData['email'],
          roles: ['member'], // 默认角色
          teamId: '',
          teamName: '系统用户',
        ));
      } catch (e) {
        // 忽略处理错误的用户
      }
    }
    
    return allMembers;
  } catch (e) {
    return [];
  }
});

// 团队成员数据模型
class TeamMember {
  final String id;
  final String name;
  final String email;
  final List<String> roles;
  final String teamId;
  final String teamName;

  const TeamMember({
    required this.id,
    required this.name,
    required this.email,
    required this.roles,
    required this.teamId,
    required this.teamName,
  });
}
