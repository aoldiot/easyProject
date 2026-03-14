import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

// Manifest API服务提供者
final manifestServiceProvider = Provider<ManifestService>((ref) {
  return ManifestService();
});

class ManifestService {
  static const String baseUrl = 'http://localhost:1111/api';
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  
  // 获取HTTP客户端
  http.Client get _client => http.Client();

  // 获取认证头
  Future<Map<String, String>> _getAuthHeaders({String? token}) async {
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    } else {
      // 如果没有提供token，尝试从本地存储获取
      final storedToken = await _getStoredToken();
      if (storedToken != null && storedToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $storedToken';
      }
    }
    
    return headers;
  }

  // 本地存储相关方法
  Future<void> _storeToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> _getStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // 公共方法：获取存储的token
  Future<String?> getStoredToken() async {
    return await _getStoredToken();
  }

  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<void> _storeUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  Future<Map<String, dynamic>?> _getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);
    if (userString != null) {
      try {
        return jsonDecode(userString) as Map<String, dynamic>;
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<void> _removeUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // ==================== 通用API方法 ====================

  // GET请求
  Future<Map<String, dynamic>> _get(String endpoint, {Map<String, String>? queryParams, String? token}) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final uriWithParams = queryParams != null 
          ? uri.replace(queryParameters: queryParams)
          : uri;
      
      final headers = await _getAuthHeaders(token: token);
      final response = await _client.get(uriWithParams, headers: headers);
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        print('❌ GET请求失败: ${response.statusCode}');
        print('❌ 响应体: ${response.body}');
        throw Exception('GET请求失败: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('GET请求异常: $e');
    }
  }

  // POST请求
  Future<Map<String, dynamic>> _post(String endpoint, Map<String, dynamic> data, {String? token}) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getAuthHeaders(token: token);
      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        print('❌ POST请求失败: ${response.statusCode}');
        print('❌ 响应头: ${response.headers}');
        print('❌ 响应体: ${response.body}');
        throw Exception('POST请求失败: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('POST请求异常: $e');
    }
  }

  // PUT请求
  Future<Map<String, dynamic>> _put(String endpoint, Map<String, dynamic> data, {String? token}) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getAuthHeaders(token: token);
      final response = await _client.put(
        uri,
        headers: headers,
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        print('❌ PUT请求失败: ${response.statusCode}');
        print('❌ 响应体: ${response.body}');
        throw Exception('PUT请求失败: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('PUT请求异常: $e');
    }
  }

  // PATCH请求
  Future<Map<String, dynamic>> _patch(String endpoint, Map<String, dynamic> data, {String? token}) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getAuthHeaders(token: token);
      final response = await _client.patch(
        uri,
        headers: headers,
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        print('❌ PATCH请求失败: ${response.statusCode}');
        print('❌ 响应体: ${response.body}');
        throw Exception('PATCH请求失败: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('PATCH请求异常: $e');
    }
  }

  // DELETE请求
  Future<void> _delete(String endpoint, {String? token}) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getAuthHeaders(token: token);
      final response = await _client.delete(uri, headers: headers);
      
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('DELETE请求失败: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('DELETE请求异常: $e');
    }
  }

  // ==================== 通用文档操作 ====================

  // 创建文档
  Future<Map<String, dynamic>> createDocument(String collectionId, Map<String, dynamic> data) async {
    try {
      return await _post('/collections/$collectionId', data);
    } catch (e) {
      throw Exception('创建文档失败: $e');
    }
  }

  // 获取文档列表
  Future<Map<String, dynamic>> getDocuments(String collectionId, {Map<String, String>? queryParams}) async {
    try {
      return await _get('/collections/$collectionId', queryParams: queryParams);
    } catch (e) {
      throw Exception('获取文档列表失败: $e');
    }
  }

  // 获取单个文档
  Future<Map<String, dynamic>> getDocument(String collectionId, String documentId) async {
    try {
      return await _get('/collections/$collectionId/$documentId');
    } catch (e) {
      throw Exception('获取文档失败: $e');
    }
  }

  // 更新文档
  Future<Map<String, dynamic>> updateDocument(String collectionId, String documentId, Map<String, dynamic> data) async {
    try {
      return await _put('/collections/$collectionId/$documentId', data);
    } catch (e) {
      throw Exception('更新文档失败: $e');
    }
  }

  // 删除文档
  Future<void> deleteDocument(String collectionId, String documentId) async {
    try {
      await _delete('/collections/$collectionId/$documentId');
    } catch (e) {
      throw Exception('删除文档失败: $e');
    }
  }

  // ==================== 任务管理 (用于缺陷) ====================

  // 创建任务
  Future<Task> createTask(Map<String, dynamic> data) async {
    try {
      final response = await _post('/collections/tasks', data);
      return Task.fromMap(response);
    } catch (e) {
      throw Exception('创建任务失败: $e');
    }
  }

  // 获取任务列表
  Future<List<Task>> getTasks({Map<String, String>? queryParams}) async {
    try {
      final response = await _get('/collections/tasks', queryParams: queryParams);
      final List<dynamic> tasksData = response['data'] ?? [];
      return tasksData.map((taskData) => Task.fromMap(taskData)).toList();
    } catch (e) {
      throw Exception('获取任务列表失败: $e');
    }
  }

  // 根据项目获取任务列表
  Future<List<Task>> getTasksByProject(String projectId) async {
    try {
      // 根据 Manifest 文档，需要先加载关系，然后使用关系查询
      // 只获取 taskType 为 task 的任务
      final queryParams = {
        'relations': 'projects',
        'projects.id_eq': projectId,
        'taskType_eq': 'task', // 只获取任务类型的任务，排除缺陷
      };
      return await getTasks(queryParams: queryParams);
    } catch (e) {
      throw Exception('获取项目任务列表失败: $e');
    }
  }

  // 获取缺陷列表 (taskType为bug的任务)
  Future<List<Task>> getDefects({String? projectId}) async {
    try {
      final queryParams = <String, String>{'taskType_eq': 'bug'};
      if (projectId != null) {
        queryParams['relations'] = 'projects';
        queryParams['projects.id_eq'] = projectId; // 使用关系名称进行查询
      }
      return await getTasks(queryParams: queryParams);
    } catch (e) {
      throw Exception('获取缺陷列表失败: $e');
    }
  }

  // 获取单个任务
  Future<Task> getTask(String taskId) async {
    try {
      final response = await _get('/collections/tasks/$taskId');
      return Task.fromMap(response);
    } catch (e) {
      throw Exception('获取任务详情失败: $e');
    }
  }

  // 更新任务
  Future<Task> updateTask(String taskId, Map<String, dynamic> data) async {
    try {
      final response = await _patch('/collections/tasks/$taskId', data);
      return Task.fromMap(response);
    } catch (e) {
      throw Exception('更新任务失败: $e');
    }
  }

  // 删除任务
  Future<void> deleteTask(String taskId) async {
    try {
      await _delete('/collections/tasks/$taskId');
    } catch (e) {
      throw Exception('删除任务失败: $e');
    }
  }

  // ==================== 项目管理 ====================

  // 获取项目列表
  Future<List<Map<String, dynamic>>> getProjects({Map<String, String>? queryParams}) async {
    try {
      final response = await _get('/collections/projects', queryParams: queryParams);
      final List<dynamic> projectsData = response['data'] ?? [];
      return projectsData.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('获取项目列表失败: $e');
    }
  }

  // 获取单个项目
  Future<Map<String, dynamic>> getProject(String projectId) async {
    try {
      return await _get('/collections/projects/$projectId', queryParams: {'relations': 'pointsFormulas'});
    } catch (e) {
      throw Exception('获取项目详情失败: $e');
    }
  }

  // 创建项目
  Future<Map<String, dynamic>> createProject(Map<String, dynamic> data) async {
    try {
      return await _post('/collections/projects', data);
    } catch (e) {
      throw Exception('创建项目失败: $e');
    }
  }

  // 更新项目
  Future<Map<String, dynamic>> updateProject(String projectId, Map<String, dynamic> data) async {
    try {
      return await _put('/collections/projects/$projectId', data);
    } catch (e) {
      throw Exception('更新项目失败: $e');
    }
  }

  // 删除项目
  Future<void> deleteProject(String projectId) async {
    try {
      await _delete('/collections/projects/$projectId');
    } catch (e) {
      throw Exception('删除项目失败: $e');
    }
  }

  // ==================== 用户管理 ====================

  // 获取用户列表
  Future<List<Map<String, dynamic>>> getUsers({Map<String, String>? queryParams}) async {
    try {
      final response = await _get('/collections/users', queryParams: queryParams);
      final List<dynamic> usersData = response['data'] ?? [];
      return usersData.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('获取用户列表失败: $e');
    }
  }

  // 获取单个用户
  Future<Map<String, dynamic>> getUser(String userId) async {
    try {
      return await _get('/collections/users/$userId');
    } catch (e) {
      throw Exception('获取用户详情失败: $e');
    }
  }

  // 创建用户
  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    try {
      return await _post('/collections/users', data);
    } catch (e) {
      throw Exception('创建用户失败: $e');
    }
  }

  // 更新用户
  Future<Map<String, dynamic>> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      return await _put('/collections/users/$userId', data);
    } catch (e) {
      throw Exception('更新用户失败: $e');
    }
  }

  // 更新用户当前组织
  Future<Map<String, dynamic>> updateUserCurrentOrganization(String userId, String organizationId, {String? token}) async {
    try {
      print('🔍 更新用户当前组织: userId=$userId, organizationId=$organizationId');
      print('🔍 使用token: ${token != null ? '已提供' : '未提供'}');
      
      final data = {
        'currentOrganizationId': organizationId,
      };
      
      print('🔍 发送数据: $data');
      print('🔍 请求URL: /collections/users/$userId (PATCH)');
      
      final result = await _patch('/collections/users/$userId', data, token: token);
      print('✅ 用户当前组织更新成功: $result');
      
      // 更新本地存储的用户信息
      final updatedUser = await getCurrentUser(token: token);
      await _storeUser(updatedUser);
      
      return result;
    } catch (e) {
      print('❌ 更新用户当前组织失败: $e');
      print('❌ 错误详情: ${e.toString()}');
      throw Exception('更新用户当前组织失败: $e');
    }
  }

  // 删除用户
  Future<void> deleteUser(String userId) async {
    try {
      await _delete('/collections/users/$userId');
    } catch (e) {
      throw Exception('删除用户失败: $e');
    }
  }

  // ==================== 认证相关 ====================

  // 用户登录
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final data = {
        'email': email,
        'password': password,
      };
      final result = await _post('/auth/users/login', data);
      
      // 登录API只返回token，需要根据email获取用户信息
      if (result.containsKey('token')) {
        final token = result['token'] as String;
        
        // 保存token到本地存储
        await _storeToken(token);
        
        // 根据email查询用户信息
        final usersResponse = await _get('/collections/users', queryParams: {'email_eq': email}, token: token);
        final users = usersResponse['data'] as List?;
        
        if (users != null && users.isNotEmpty) {
          final user = users.first as Map<String, dynamic>;
          
          // 保存用户信息到本地存储
          await _storeUser(user);
          
          return {
            'token': token,
            'user': user,
          };
        } else {
          throw Exception('无法找到用户信息');
        }
      } else {
        throw Exception('登录响应缺少token');
      }
    } catch (e) {
      throw Exception('登录失败: $e');
    }
  }

  // 用户注册
  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final result = await _post('/collections/users', userData);
      
      // 注册API直接返回用户数据，包装成统一格式
      return {
        'user': result,
      };
    } catch (e) {
      throw Exception('注册失败: $e');
    }
  }

  // 检查是否已登录
  Future<bool> isLoggedIn() async {
    try {
      final token = await _getStoredToken();
      final user = await _getStoredUser();
      
      // 检查是否有有效的token和用户信息
      if (token != null && token.isNotEmpty && user != null && user['id'] != null) {
        // 验证token是否仍然有效（可选：调用API验证）
        try {
          await _get('/auth/users/me', token: token);
          return true;
        } catch (e) {
          // token无效，清除本地存储
          await _removeToken();
          await _removeUser();
          return false;
        }
      }
      
      return false;
    } catch (e) {
      return false;
    }
  }

  // 获取当前用户信息
  Future<Map<String, dynamic>> getCurrentUser({String? token}) async {
    try {
      // 如果没有提供token，尝试从本地存储获取
      String? actualToken = token;
      if (actualToken == null || actualToken.isEmpty) {
        actualToken = await _getStoredToken();
      }
      
      if (actualToken == null || actualToken.isEmpty) {
        // 尝试从本地存储获取用户信息
        final storedUser = await _getStoredUser();
        if (storedUser != null) {
          return storedUser;
        }
        throw Exception('需要认证token才能获取用户信息');
      }
      
      print('🔍 调用 /auth/users/me 获取当前用户信息');
      print('🔍 使用token: ${actualToken.substring(0, 10)}...');
      
      // 从API获取当前用户信息
      final response = await _get('/auth/users/me', token: actualToken);
      
      print('🔍 获取用户信息成功: $response');
      
      // 更新本地存储的用户信息
      await _storeUser(response);
      
      return response;
    } catch (e) {
      print('❌ 获取用户信息失败: $e');
      
      // 如果API调用失败，尝试从本地存储获取
      final storedUser = await _getStoredUser();
      if (storedUser != null) {
        return storedUser;
      }
      
      // 如果本地也没有，返回模拟数据用于测试
      return {
        'id': '00000000-0000-0000-0000-000000000001', // 使用有效的UUID格式
        'name': '当前用户',
        'email': 'user@example.com',
      };
    }
  }

  // 用户退出登录
  Future<void> logout() async {
    try {
      // 清除本地存储的token和用户信息
      await _removeToken();
      await _removeUser();
    } catch (e) {
      throw Exception('退出登录失败: $e');
    }
  }


  // ==================== 搜索和筛选 ====================

  // 搜索任务
  Future<List<Task>> searchTasks(String keyword, {String? projectId, String? taskType}) async {
    try {
      final queryParams = <String, String>{
        'title_like': '%$keyword%', // 使用title字段进行模糊搜索
      };
      if (projectId != null) {
        queryParams['projectsId_eq'] = projectId; // 使用正确的关系字段名
      }
      if (taskType != null) {
        queryParams['taskType_eq'] = taskType;
      }
      return await getTasks(queryParams: queryParams);
    } catch (e) {
      throw Exception('搜索任务失败: $e');
    }
  }

  // 按状态筛选任务
  Future<List<Task>> getTasksByStatus(String status, {String? projectId, String? taskType}) async {
    try {
      final queryParams = <String, String>{
        'status_eq': status,
      };
      if (projectId != null) {
        queryParams['projectsId_eq'] = projectId; // 使用正确的关系字段名
      }
      if (taskType != null) {
        queryParams['taskType_eq'] = taskType;
      }
      return await getTasks(queryParams: queryParams);
    } catch (e) {
      throw Exception('按状态筛选任务失败: $e');
    }
  }

  // 按优先级筛选任务
  Future<List<Task>> getTasksByPriority(String priority, {String? projectId, String? taskType}) async {
    try {
      final queryParams = <String, String>{
        'priority_eq': priority,
      };
      if (projectId != null) {
        queryParams['projectsId_eq'] = projectId; // 使用正确的关系字段名
      }
      if (taskType != null) {
        queryParams['taskType_eq'] = taskType;
      }
      return await getTasks(queryParams: queryParams);
    } catch (e) {
      throw Exception('按优先级筛选任务失败: $e');
    }
  }

  // 按负责人筛选任务
  Future<List<Task>> getTasksByAssignee(String assignee, {String? projectId, String? taskType}) async {
    try {
      final queryParams = <String, String>{
        'assignee_eq': assignee,
      };
      if (projectId != null) {
        queryParams['projectsId_eq'] = projectId; // 使用正确的关系字段名
      }
      if (taskType != null) {
        queryParams['taskType_eq'] = taskType;
      }
      return await getTasks(queryParams: queryParams);
    } catch (e) {
      throw Exception('按负责人筛选任务失败: $e');
    }
  }

  // ==================== 组织管理 ====================

  // 获取组织列表
  Future<List<Map<String, dynamic>>> getOrganizations({Map<String, String>? queryParams}) async {
    try {
      final response = await _get('/collections/organizations', queryParams: queryParams);
      final List<dynamic> organizationsData = response['data'] ?? [];
      return organizationsData.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('获取组织列表失败: $e');
    }
  }

  // 获取用户所属的组织列表
  Future<List<Map<String, dynamic>>> getUserOrganizations(String userId) async {
    try {
      print('🔍 获取用户组织列表，用户ID: $userId');
      
      // 直接查询组织集合，使用关系查询
      final response = await _get('/collections/organizations', 
          queryParams: {
            'relations': 'users',
            'users.id_eq': userId,
            'perPage': '100',
          });
      
      print('🔍 组织查询响应: $response');
      
      final List<dynamic> organizationsData = response['data'] ?? [];
      final organizations = organizationsData.cast<Map<String, dynamic>>();
      
      print('✅ 获取到 ${organizations.length} 个组织');
      return organizations;
    } catch (e) {
      print('❌ 获取用户组织列表失败: $e');
      throw Exception('获取用户组织列表失败: $e');
    }
  }

  // 获取单个组织
  Future<Map<String, dynamic>> getOrganization(String organizationId) async {
    try {
      return await _get('/collections/organizations/$organizationId');
    } catch (e) {
      throw Exception('获取组织详情失败: $e');
    }
  }

  // 创建组织
  Future<Map<String, dynamic>> createOrganization(Map<String, dynamic> data, {String? token}) async {
    try {
      print('🔍 发送创建组织请求到: /collections/organizations');
      print('🔍 请求数据: $data');
      print('🔍 认证token: ${token != null ? '已提供' : '未提供'}');
      print('🔍 usersId字段: ${data['usersId']}');
      print('🔍 usersId类型: ${data['usersId'].runtimeType}');
      print('🔍 usersId是否为空: ${data['usersId'] == null || data['usersId'].toString().isEmpty}');
      
      final result = await _post('/collections/organizations', data, token: token);
      print('🔍 创建组织成功: $result');
      
      // 创建组织后，在 user-organizations 表中添加创建者记录
      final organizationId = result['id'] as String?;
      final userId = data['usersId'] as String?;
      
      if (organizationId != null && userId != null) {
        try {
          final now = DateTime.now();
          final userOrgData = {
            'usersId': userId,
            'organizationsId': organizationId,
            'role': 'owner', // 创建者默认为所有者
            'permissions': 'all', // 所有者拥有所有权限
            'joinedAt': now.toIso8601String(),
            'lastActiveAt': now.toIso8601String(),
            'invitedBy': userId, // 创建者自己邀请自己
            'isActive': true,
            'isPending': false,
            'notes': '组织创建者',
          };
          
          print('🔍 创建用户组织关系: $userOrgData');
          await createUserOrganization(userOrgData, token: token);
          print('✅ 用户组织关系创建成功');
        } catch (e) {
          print('⚠️ 创建用户组织关系失败，但组织已创建: $e');
          // 不抛出异常，因为组织已经创建成功
        }
      }
      
      return result;
    } catch (e) {
      print('❌ 创建组织失败详情: $e');
      throw Exception('创建组织失败: $e');
    }
  }

  // 更新组织
  Future<Map<String, dynamic>> updateOrganization(String organizationId, Map<String, dynamic> data, {String? token}) async {
    try {
      print('🔍 更新组织: $organizationId');
      print('🔍 更新数据: $data');
      print('🔍 认证token: ${token != null ? '已提供' : '未提供'}');
      
      final result = await _put('/collections/organizations/$organizationId', data, token: token);
      print('🔍 更新组织成功: $result');
      return result;
    } catch (e) {
      print('❌ 更新组织失败: $e');
      throw Exception('更新组织失败: $e');
    }
  }

  // 删除组织
  Future<void> deleteOrganization(String organizationId) async {
    try {
      await _delete('/collections/organizations/$organizationId');
    } catch (e) {
      throw Exception('删除组织失败: $e');
    }
  }

  // ==================== 成员管理相关 ====================

  // 获取组织成员列表
  Future<Map<String, dynamic>> getOrganizationMembers(String organizationId) async {
    try {
      print('🔍 获取组织成员列表，组织ID: $organizationId');
      
      // 使用 relations 参数来包含用户和组织信息，并过滤特定组织
      return await _get('/collections/user-organizations', 
          queryParams: {
            'relations': 'users,organizations',
            'organizations.id_eq': organizationId, // 过滤特定组织的成员
            'perPage': '100',
          });
    } catch (e) {
      print('❌ 获取组织成员失败: $e');
      throw Exception('获取组织成员失败: $e');
    }
  }

  // 创建用户组织关系
  Future<Map<String, dynamic>> createUserOrganization(Map<String, dynamic> data, {String? token}) async {
    try {
      print('🔍 发送创建用户组织关系请求到: /collections/user-organizations');
      print('🔍 请求数据: $data');
      print('🔍 认证token: ${token != null ? '已提供' : '未提供'}');
      
      final result = await _post('/collections/user-organizations', data, token: token);
      print('🔍 创建用户组织关系成功: $result');
      return result;
    } catch (e) {
      print('❌ 创建用户组织关系失败详情: $e');
      throw Exception('创建用户组织关系失败: $e');
    }
  }

  // 更新用户组织关系
  Future<Map<String, dynamic>> updateUserOrganization(String userOrganizationId, Map<String, dynamic> data, {String? token}) async {
    try {
      print('🔍 更新用户组织关系: $userOrganizationId');
      print('🔍 更新数据: $data');
      print('🔍 认证token: ${token != null ? '已提供' : '未提供'}');
      
      final result = await _put('/collections/user-organizations/$userOrganizationId', data, token: token);
      print('🔍 更新用户组织关系成功: $result');
      return result;
    } catch (e) {
      print('❌ 更新用户组织关系失败: $e');
      throw Exception('更新用户组织关系失败: $e');
    }
  }

  // 删除用户组织关系
  Future<void> deleteUserOrganization(String userOrganizationId, {String? token}) async {
    try {
      print('🗑️ 删除用户组织关系: $userOrganizationId');
      
      final uri = Uri.parse('$baseUrl/collections/user-organizations/$userOrganizationId');
      final headers = await _getAuthHeaders(token: token);
      final response = await _client.delete(uri, headers: headers);
      
      if (response.statusCode == 200) {
        print('✅ 删除用户组织关系成功');
      } else {
        print('❌ 删除用户组织关系失败: ${response.statusCode}');
        print('❌ 响应体: ${response.body}');
        throw Exception('删除用户组织关系失败: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ 删除用户组织关系异常: $e');
      throw Exception('删除用户组织关系失败: $e');
    }
  }

  // 搜索用户
  Future<Map<String, dynamic>> searchUsers(String query) async {
    try {
      print('🔍 搜索用户: $query');
      
      // 如果查询为空，返回空结果
      if (query.trim().isEmpty) {
        return {'data': []};
      }
      
      // 根据 Manifest 文档，使用 _like 操作符进行模糊搜索
      return await _get('/collections/users', 
          queryParams: {
            'name_like': '%${query.trim()}%', // 使用 name_like 进行模糊搜索
            'perPage': '20', // 限制返回结果数量
            'isActive_eq': 'true', // 只搜索活跃用户，使用 _eq 操作符
          });
    } catch (e) {
      print('❌ 搜索用户失败: $e');
      throw Exception('搜索用户失败: $e');
    }
  }

  // ==================== 文件上传相关 ====================

  // 上传图片到Manifest
  // 根据官方文档: https://manifest.build/docs/upload
  Future<Map<String, dynamic>> uploadImage({
    required String entity,
    required String property,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    try {
      print('🔍 上传图片到Manifest: entity=$entity, property=$property, fileName=$fileName');
      
      // 使用Manifest官方API路径
      final uri = Uri.parse('$baseUrl/upload/image');
      final request = http.MultipartRequest('POST', uri);
      
      // 添加认证头
      final token = await _getStoredToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      
      // 根据官方文档，添加必需的表单字段
      request.fields['entity'] = entity;
      request.fields['property'] = property;
      
      // 添加图片文件（字段名必须是 'image'）
      request.files.add(
        http.MultipartFile.fromBytes(
          'image', // 官方文档指定的字段名
          imageBytes,
          filename: fileName,
        ),
      );
      
      print('🔍 发送上传请求到: $uri');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      print('🔍 上传响应状态: ${response.statusCode}');
      print('🔍 上传响应内容: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = jsonDecode(response.body) as Map<String, dynamic>;
        print('✅ 图片上传成功');
        print('✅ 返回数据: $result');
        
        // Manifest返回格式: { "medium": "url", "thumbnail": "url" }
        return result;
      } else {
        print('❌ 图片上传失败: ${response.statusCode}');
        print('❌ 响应体: ${response.body}');
        throw Exception('图片上传失败: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ 图片上传异常: $e');
      throw Exception('图片上传失败: $e');
    }
  }

  // 上传文件
  Future<Map<String, dynamic>> uploadFile({
    required String entity,
    required String property,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    try {
      print('🔍 上传文件: entity=$entity, property=$property, fileName=$fileName');
      
      final uri = Uri.parse('$baseUrl/upload/file');
      final request = http.MultipartRequest('POST', uri);
      
      // 添加认证头
      final token = await _getStoredToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      
      // 添加表单字段
      request.fields['entity'] = entity;
      request.fields['property'] = property;
      
      // 添加文件
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: fileName,
        ),
      );
      
      print('🔍 发送上传请求...');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      print('🔍 上传响应状态: ${response.statusCode}');
      print('🔍 上传响应内容: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = jsonDecode(response.body) as Map<String, dynamic>;
        print('✅ 文件上传成功: $result');
        return result;
      } else {
        print('❌ 文件上传失败: ${response.statusCode}');
        print('❌ 响应体: ${response.body}');
        throw Exception('文件上传失败: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ 文件上传异常: $e');
      throw Exception('文件上传失败: $e');
    }
  }
}