# EasyProject 项目结构文档

## 项目概述

EasyProject 是一个基于 Flutter 和 Appwrite 的项目管理系统，采用现代化的架构设计，支持多租户、团队协作和实时数据同步。

## 技术栈

- **前端框架**: Flutter 3.16.0
- **状态管理**: Riverpod 2.6.1
- **后端服务**: Appwrite 13.1.1
- **数据库**: Appwrite Database
- **认证**: Appwrite Auth
- **团队管理**: Appwrite Teams
- **构建工具**: Flutter Build Tools

## 项目结构

```
easyproject/
├── android/                          # Android 平台配置
│   ├── app/
│   │   ├── build.gradle
│   │   └── src/main/
│   └── build.gradle
├── ios/                              # iOS 平台配置
│   ├── Runner/
│   │   ├── Info.plist
│   │   └── AppDelegate.swift
│   └── Runner.xcodeproj
├── lib/                              # 主要源代码目录
│   ├── main.dart                     # 应用入口点
│   ├── models/                       # 数据模型
│   │   ├── project.dart             # 项目模型
│   │   ├── task.dart                # 任务模型
│   │   ├── defect.dart              # 缺陷模型
│   │   ├── user.dart                # 用户模型
│   │   ├── team.dart                # 团队模型
│   │   ├── user_team.dart           # 用户团队关系模型
│   │   ├── department.dart          # 部门模型（已废弃）
│   │   └── points_formula.dart      # 积分公式模型
│   ├── providers/                    # 状态管理
│   │   ├── auth_provider.dart       # 认证状态管理
│   │   ├── navigation_provider.dart # 导航状态管理
│   │   ├── project_provider.dart    # 项目状态管理
│   │   ├── task_provider.dart       # 任务状态管理
│   │   ├── defect_provider.dart     # 缺陷状态管理
│   │   ├── team_provider.dart       # 团队状态管理（已废弃）
│   │   ├── tenant_provider.dart     # 租户状态管理
│   │   └── points_formula_provider.dart # 积分公式状态管理
│   ├── screens/                      # 页面组件
│   │   ├── main_screen.dart         # 主界面
│   │   ├── login_screen.dart        # 登录页面
│   │   ├── project_detail_screen.dart # 项目详情页
│   │   ├── defect_management_screen.dart # 缺陷管理页
│   │   ├── points_formula_management_screen.dart # 积分公式管理页
│   │   ├── points_management_screen.dart # 积分管理页
│   │   ├── project_points_screen.dart # 项目积分页
│   │   ├── add_project_screen.dart  # 添加项目页（已废弃）
│   ├── widgets/                      # 可复用组件
│   │   ├── sidebar.dart             # 侧边栏
│   │   ├── content_area.dart        # 内容区域
│   │   ├── project_management_page.dart # 项目管理页面
│   │   ├── task_list_view.dart      # 任务列表视图
│   │   ├── split_gantt_board.dart   # 分割甘特图板
│   │   ├── gantt_chart.dart         # 甘特图组件
│   │   ├── add_project_dialog.dart  # 添加项目对话框
│   │   ├── edit_project_dialog.dart # 编辑项目对话框
│   │   ├── create_task_dialog.dart  # 创建任务对话框
│   │   ├── edit_task_dialog.dart    # 编辑任务对话框
│   │   ├── create_defect_dialog.dart # 创建缺陷对话框
│   │   ├── edit_defect_dialog.dart  # 编辑缺陷对话框
│   │   ├── create_team_dialog.dart  # 创建团队对话框
│   │   ├── invite_member_dialog.dart # 邀请成员对话框
│   │   ├── add_user_dialog.dart     # 添加用户对话框
│   │   ├── formula_expression_field.dart # 公式表达式字段
│   │   └── variable_insert_dialog.dart # 变量插入对话框
│   ├── services/                     # 服务层
│   │   ├── appwrite_service.dart    # Appwrite 服务封装
│   │   ├── points_calculation_service.dart # 积分计算服务
│   │   ├── points_formula_service.dart # 积分公式服务
│   │   └── project_member_points_service.dart # 项目成员积分服务
│   └── utils/                        # 工具类（待扩展）
├── web/                              # Web 平台配置
│   ├── index.html
│   └── web/
├── docs/                             # 项目文档
│   ├── database_schema.md           # 数据库表结构
│   ├── business_logic.md            # 业务逻辑文档
│   ├── api_reference.md             # API 接口文档
│   ├── deployment_guide.md          # 部署指南
│   └── project_structure.md         # 项目结构文档
├── test/                             # 测试文件
│   └── widget_test.dart
├── pubspec.yaml                      # 项目依赖配置
├── pubspec.lock                      # 依赖版本锁定
├── README.md                         # 项目说明
└── .gitignore                        # Git 忽略文件
```

## 核心模块详解

### 1. 应用入口 (`main.dart`)

```dart
void main() {
  runApp(
    ProviderScope(
      child: EasyProjectApp(),
    ),
  );
}
```

**职责**:
- 初始化 Riverpod 状态管理
- 配置应用主题
- 设置路由和导航

### 2. 数据模型 (`models/`)

#### Project 模型
```dart
class Project {
  final String id;
  final String name;
  final String? description;
  final String? projectLead;
  final DateTime? startTime;
  final DateTime? endTime;
  final List<String> members;
  final String tenantId;
  final String? teamId;
  final DateTime createTime;
  final DateTime updateTime;
}
```

#### Defect 模型
```dart
class Defect {
  final String id;
  final String projectId;
  final String title;
  final String assignee;
  final DateTime startTime;
  final DateTime endTime;
  final DefectPriority priority;
  final DefectStatus status;
  final String description;
  final String? parentDefectId;
  final List<String> subtaskIds;
  final int progress; // 0-100
  final String? icon;
  final DefectType type;
}

enum DefectStatus {
  open('待处理'),
  inProgress('处理中'),
  resolved('已解决'),
  closed('已关闭'),
  reopened('重新打开');
}

enum DefectPriority {
  low('低'),
  medium('中'),
  high('高'),
  critical('严重');
}

enum DefectType {
  bug('缺陷'),
  enhancement('改进'),
  feature('功能'),
  task('任务');
}
```

#### Task 模型
```dart
class Task {
  final String id;
  final String title;
  final String? description;
  final String projectId;
  final String? assignee;
  final DateTime? startTime;
  final DateTime? endTime;
  final String priority;
  final String status;
  final String tenantId;
  final String? teamId;
  final DateTime createTime;
  final DateTime updateTime;
}
```

#### User 模型
```dart
class User {
  final String id;
  final String name;
  final String phone;
  final String password;
  final String? departmentId;
  final String avatar;
  final String? email;
  final String role;
  final bool isActive;
  final String defaultTenantId;
  final DateTime createTime;
  final DateTime updateTime;
}
```

### 3. 状态管理 (`providers/`)

#### 认证状态管理 (`auth_provider.dart`)
```dart
class AuthNotifier extends StateNotifier<AuthState> {
  // 用户登录
  Future<void> login({required String phone, required String password});
  
  // 用户注册
  Future<void> register({required String name, required String phone, required String password});
  
  // 用户登出
  Future<void> logout();
  
  // 检查认证状态
  Future<void> _checkAuthStatus();
}
```

#### 缺陷状态管理 (`defect_provider.dart`)
```dart
class DefectNotifier extends StateNotifier<AsyncValue<List<Defect>>> {
  // 加载项目缺陷列表
  Future<void> loadForProject(String projectId);
  
  // 创建缺陷
  Future<void> createDefect({required Defect defect, required String tenantId, required String defectNumber});
  
  // 更新缺陷
  Future<void> updateDefect({required String defectId, required Map<String, dynamic> data, required String projectId});
  
  // 删除缺陷
  Future<void> deleteDefect({required String defectId, required String projectId});
}
```

#### 项目状态管理 (`project_provider.dart`)
```dart
class ProjectNotifier extends StateNotifier<AsyncValue<List<Project>>> {
  // 加载项目列表
  Future<void> loadProjects();
  
  // 创建项目
  Future<void> createProject(Project project);
  
  // 更新项目
  Future<void> updateProject(Project project);
  
  // 删除项目
  Future<void> deleteProject(String projectId);
}
```

```

### 4. 页面组件 (`screens/`)

#### 主界面 (`main_screen.dart`)
```dart
class MainScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('EasyProject'),
        actions: [
          // 用户信息和登出按钮
        ],
      ),
      body: Row(
        children: [
          Sidebar(),           // 侧边栏
          Expanded(
            child: ContentArea(), // 内容区域
          ),
        ],
      ),
    );
  }
}
```

#### 登录页面 (`login_screen.dart`)
```dart
class LoginScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // 登录表单和逻辑
}
```

#### 缺陷管理页面 (`defect_management_screen.dart`)
```dart
class DefectManagementScreen extends ConsumerWidget {
  final Project project;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // 工具栏（搜索、筛选、新建）
        // 缺陷列表
      ],
    );
  }
}
```

```

### 5. 可复用组件 (`widgets/`)

#### 侧边栏 (`sidebar.dart`)
```dart
class Sidebar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: 250,
      child: Column(
        children: [
          // 项目 Logo 和名称
          // 用户信息
          // 导航菜单
        ],
      ),
    );
  }
}
```

#### 项目管理页面 (`project_management_page.dart`)
```dart
class ProjectManagementPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // 项目类型切换
        // 搜索和筛选
        // 项目列表
      ],
    );
  }
}
```

#### 任务列表视图 (`task_list_view.dart`)
```dart
class TaskListView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      itemBuilder: (context, index) {
        // 任务项组件
      },
    );
  }
}
```

#### 甘特图视图 (`gantt_chart.dart`)
```dart
class GanttChart extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        // 时间轴
        // 任务条
        // 依赖关系线
      ],
    );
  }
}
```

#### 缺陷对话框组件
```dart
// 创建缺陷对话框
class CreateDefectDialog extends ConsumerStatefulWidget {
  final String projectId;
  final String? parentDefectId;
}

// 编辑缺陷对话框
class EditDefectDialog extends ConsumerStatefulWidget {
  final Defect defect;
}
```

### 6. 服务层 (`services/`)

#### Appwrite 服务 (`appwrite_service.dart`)
```dart
class AppwriteService {
  // 认证相关
  Future<models.User> register({required String name, required String phone, required String password});
  Future<models.Session> login({required String phone, required String password});
  Future<void> logout();
  
  
  // 项目管理
  Future<models.Document> createProject(Map<String, dynamic> data, {String? tenantId});
  Future<models.DocumentList> getProjects({List<String>? queries});
  
  // 任务管理
  Future<models.Document> createTask(Map<String, dynamic> data, {String? tenantId});
  Future<models.DocumentList> getTasks({List<String>? queries});
  Future<models.DocumentList> getTasksByProject({required String projectId});
  Future<models.Document> updateTask({required String taskId, required Map<String, dynamic> data});
  Future<void> deleteTask({required String taskId});
  
  // 缺陷管理
  Future<models.Document> createDefect(Map<String, dynamic> data, {String? tenantId});
  Future<models.DocumentList> getDefects({List<String>? queries});
  Future<models.DocumentList> getDefectsByProject({required String projectId});
  Future<models.Document> updateDefect({required String defectId, required Map<String, dynamic> data});
  Future<void> deleteDefect({required String defectId});
}
```

## 架构设计原则

### 1. 分层架构

```
┌─────────────────┐
│   UI Layer      │  ← Flutter Widgets
├─────────────────┤
│  State Layer    │  ← Riverpod Providers
├─────────────────┤
│  Service Layer  │  ← AppwriteService
├─────────────────┤
│  Data Layer     │  ← Appwrite Database
└─────────────────┘
```

### 2. 状态管理策略

- **全局状态**: 使用 `StateNotifierProvider`
- **局部状态**: 使用 `StateProvider`
- **异步状态**: 使用 `FutureProvider`
- **依赖注入**: 使用 `Provider`

### 3. 数据流

```
User Action → Notifier → Service → API → Database
     ↓
UI Update ← State Change ← Response ← API Response
```

### 4. 错误处理

```dart
// 统一错误处理
try {
  final result = await apiCall();
  return result;
} catch (e) {
  if (e.toString().contains('user_already_exists')) {
    throw Exception('用户已存在');
  } else {
    throw Exception('操作失败: $e');
  }
}
```

## 代码规范

### 1. 命名规范

- **文件名**: 使用下划线命名法 (`user_profile.dart`)
- **类名**: 使用帕斯卡命名法 (`UserProfile`)
- **变量名**: 使用驼峰命名法 (`userName`)
- **常量名**: 使用全大写 (`API_ENDPOINT`)

### 2. 文件组织

- **单一职责**: 每个文件只负责一个功能
- **模块化**: 相关功能组织在同一目录
- **可复用**: 组件设计为可复用

### 3. 注释规范

```dart
/// 用户认证服务
/// 
/// 提供用户登录、注册、登出等功能
class AuthService {
  /// 用户登录
  /// 
  /// [phone] 手机号
  /// [password] 密码
  /// 
  /// 返回用户会话信息
  Future<Session> login({required String phone, required String password});
}
```

## 测试策略

### 1. 单元测试

```dart
// test/services/auth_service_test.dart
void main() {
  group('AuthService', () {
    test('should login successfully with valid credentials', () async {
      // 测试登录功能
    });
    
    test('should throw exception with invalid credentials', () async {
      // 测试错误处理
    });
  });
}
```

### 2. 集成测试

```dart
// integration_test/app_test.dart
void main() {
  group('App Integration Tests', () {
    testWidgets('should complete login flow', (tester) async {
      // 测试完整登录流程
    });
  });
}
```

## 性能优化

### 1. 状态管理优化

```dart
// 使用 autoDispose 自动释放资源
final teamListProvider = FutureProvider.autoDispose<List<models.Team>>((ref) async {
  // 实现
});

// 使用 family 避免重复创建
final teamMembersProvider = FutureProvider.family.autoDispose<List<models.Membership>, String>((ref, teamId) async {
  // 实现
});
```

### 2. UI 优化

```dart
// 使用 const 构造函数
const Text('Hello World')

// 使用 ListView.builder 处理大量数据
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemWidget(items[index]),
)
```

### 3. 网络优化

```dart
// 使用缓存减少网络请求
final cachedProvider = FutureProvider.autoDispose.family<Data, String>((ref, id) async {
  return ref.watch(dataProvider(id).future);
});
```

## 安全考虑

### 1. 数据验证

```dart
// 输入验证
String? validatePhone(String? value) {
  if (value == null || value.isEmpty) {
    return '手机号不能为空';
  }
  if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(value)) {
    return '请输入有效的手机号';
  }
  return null;
}
```

### 2. 权限控制

```dart
// 数据隔离查询
List<String> queries = [
  Query.equal('tenantId', userId),
  ...teamIds.map((id) => Query.equal('teamId', id))
];
```

## 扩展性设计

### 1. 模块化架构

- **服务层**: 封装所有外部依赖
- **状态层**: 管理应用状态
- **UI层**: 展示用户界面
- **数据层**: 定义数据结构

### 2. 插件化设计

```dart
// 可扩展的服务接口
abstract class BaseService {
  Future<void> init();
  Future<void> dispose();
}

// 具体服务实现
class AuthService implements BaseService {
  @override
  Future<void> init() async {
    // 初始化认证服务
  }
}
```

## 维护指南

### 1. 代码审查

- 检查代码规范
- 验证功能正确性
- 确保测试覆盖
- 评估性能影响

### 2. 版本管理

- 使用语义化版本号
- 维护变更日志
- 标记重要版本
- 向后兼容性

### 3. 文档更新

- 及时更新 API 文档
- 维护用户手册
- 记录已知问题
- 提供解决方案

---

*最后更新: 2024年12月*
*版本: 1.0.0*
