import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/manifest_service.dart';
import 'tenant_provider.dart';

// 认证状态
class AuthState {
  final bool isLoggedIn;
  final Map<String, dynamic>? user;
  final String? token;
  final bool isLoading;
  final String? error;

  AuthState({
    this.isLoggedIn = false,
    this.user,
    this.token,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    Map<String, dynamic>? user,
    String? token,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      user: user ?? this.user,
      token: token ?? this.token,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// 认证状态管理
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this.ref) : super(AuthState()) {
    _initializeAuth();
  }

  final Ref ref;
  final ManifestService _manifestService = ManifestService();

  void _initializeAuth() {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    state = state.copyWith(isLoading: true);
    try {
      final isLoggedIn = await _manifestService.isLoggedIn();
      if (isLoggedIn) {
        // 从本地存储获取用户信息和token
        final user = await _manifestService.getCurrentUser();
        final token = await _manifestService.getStoredToken();
        
        // 调试信息
        print('🔍 getCurrentUser返回的数据: $user');
        print('🔍 getStoredToken返回的数据: $token');
        print('🔍 user[\'id\']: ${user['id']}');
        print('🔍 user[\'id\'] == null: ${user['id'] == null}');
        
        // 验证用户数据是否包含必要的字段
        if (user['id'] == null) {
          throw Exception('用户数据缺少ID字段');
        }
        
        state = state.copyWith(
          isLoggedIn: true,
          user: user,
          token: token,
          isLoading: false,
          error: null,
        );
        
        // 设置当前用户ID
        ref.read(currentUserIdProvider.notifier).state = user['id'] as String;
      } else {
        state = state.copyWith(
          isLoggedIn: false,
          user: null,
          token: null,
          isLoading: false,
          error: null,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoggedIn: false,
        user: null,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> login({
    required String email, // 邮箱
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _manifestService.login(email, password);
      
      // 调试信息
      print('🔍 登录API返回的原始数据: $result');
      
      // 检查返回的数据结构，处理不同的API响应格式
      Map<String, dynamic> user;
      String? token;
      
      if (result.containsKey('user') && result.containsKey('token')) {
        user = result['user'] as Map<String, dynamic>;
        token = result['token'] as String;
      } else if (result.containsKey('data')) {
        user = result['data'] as Map<String, dynamic>;
        token = result['token'] as String?;
      } else {
        // 如果API直接返回用户数据
        user = result;
        token = result['token'] as String?;
      }
      
      // 调试信息
      print('🔍 解析后的用户数据: $user');
      print('🔍 解析后的token: $token');
      print('🔍 user[\'id\']: ${user['id']}');
      print('🔍 user[\'id\'] == null: ${user['id'] == null}');
      
      // 验证用户数据是否包含必要的字段
      if (user['id'] == null) {
        throw Exception('用户数据缺少ID字段');
      }
      
      if (token == null || token.isEmpty) {
        throw Exception('登录响应缺少token');
      }
      
      state = state.copyWith(
        isLoggedIn: true,
        user: user,
        token: token,
        isLoading: false,
        error: null,
      );
      
      // 设置当前用户ID
      ref.read(currentUserIdProvider.notifier).state = user['id'] as String;
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoggedIn: false,
        user: null,
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? departmentId,
    String? role,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userData = {
        'name': name,
        'email': email,
        'password': password,
      };
      final result = await _manifestService.register(userData);
      
      // 调试信息
      print('🔍 注册API返回的原始数据: $result');
      
      // 检查返回的数据结构，处理不同的API响应格式
      Map<String, dynamic> user;
      if (result.containsKey('user')) {
        user = result['user'] as Map<String, dynamic>;
      } else if (result.containsKey('data')) {
        user = result['data'] as Map<String, dynamic>;
      } else {
        // 如果API直接返回用户数据
        user = result;
      }
      
      // 调试信息
      print('🔍 解析后的用户数据: $user');
      print('🔍 user[\'id\']: ${user['id']}');
      print('🔍 user[\'id\'] == null: ${user['id'] == null}');
      
      // 验证用户数据是否包含必要的字段
      if (user['id'] == null) {
        throw Exception('用户数据缺少ID字段');
      }
      
      state = state.copyWith(
        isLoggedIn: true,
        user: user,
        isLoading: false,
        error: null,
      );
      
      // 设置当前用户ID
      ref.read(currentUserIdProvider.notifier).state = user['id'] as String;
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoggedIn: false,
        user: null,
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await _manifestService.logout();
    } catch (e) {
      // 即使退出登录失败，我们也清除本地状态
      print('退出登录时出现错误: $e');
    }
    
    // 无论退出登录是否成功，都清除本地状态
    state = state.copyWith(
      isLoggedIn: false,
      user: null,
      isLoading: false,
      error: null,
    );
    
    // 清除当前用户ID
    ref.read(currentUserIdProvider.notifier).state = null;
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  // 刷新用户信息
  Future<void> refreshUserInfo() async {
    try {
      final user = await _manifestService.getCurrentUser();
      state = state.copyWith(user: user);
    } catch (e) {
      print('❌ 刷新用户信息失败: $e');
    }
  }
}

// 认证提供者
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

// 便捷访问器
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isLoggedIn;
});

final currentUserProvider = Provider<Map<String, dynamic>?>((ref) {
  return ref.watch(authProvider).user;
});

final authLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isLoading;
});

final authErrorProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).error;
});
