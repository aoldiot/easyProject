# EasyProject 业务逻辑文档

## 系统架构

### 技术栈

- **前端**: Flutter + Riverpod (状态管理)
- **后端**: Appwrite (BaaS)
- **数据库**: Appwrite Database
- **认证**: Appwrite Auth

### 核心模块

1. **用户认证模块** (`auth_provider.dart`)
2. **项目管理模块** (`project_provider.dart`)
3. **任务管理模块** (`task_provider.dart`)
4. **缺陷管理模块** (`defect_provider.dart`)
5. **导航模块** (`navigation_provider.dart`)

## 用户认证流程

### 注册流程

```mermaid
graph TD
    A[用户输入手机号/密码] --> B[检查手机号是否已存在]
    B -->|存在| C[返回错误：手机号已存在]
    B -->|不存在| D[生成用户ID]
    D --> E[创建Appwrite Auth用户]
    E --> F[创建个人租户记录]
    F --> G[创建用户详细信息]
    G --> H[注册成功]
```

**关键代码**:
```dart
// 检查手机号唯一性
final existingPhone = await _databases.listDocuments(
  databaseId: databaseId,
  collectionId: 'users',
  queries: [Query.equal('phone', phone)],
);

// 创建认证用户
final user = await _account.create(
  userId: userId,
  email: '$phone@easyproject.local', // 虚拟邮箱
  password: password,
  name: name,
);
```

### 登录流程

```mermaid
graph TD
    A[用户输入手机号/密码] --> B[转换为虚拟邮箱]
    B --> C[调用Appwrite Auth登录]
    C -->|成功| D[获取用户会话]
    C -->|失败| E[返回登录错误]
    D --> F[更新本地状态]
    F --> G[跳转到主界面]
```

**关键代码**:
```dart
// 手机号登录
return await _account.createEmailPasswordSession(
  email: '$phone@easyproject.local',
  password: password,
);
```

## 数据隔离策略

### 多租户架构

1. **个人租户**: 每个用户拥有独立的个人空间
2. **团队租户**: 通过 Appwrite Teams 实现团队协作

### 数据访问规则

```dart
// 个人数据查询
Query.equal('tenantId', userId)

// 团队数据查询  
Query.equal('teamId', teamId)

// 组合查询（个人 + 团队数据）
List<String> queries = [
  Query.equal('tenantId', userId),
  ...teamIds.map((id) => Query.equal('teamId', id))
];
```

### 权限控制

| 数据类型 | 访问权限 | 实现方式 |
|----------|----------|----------|
| 个人项目 | 仅本人 | `tenantId = userId` |
| 个人任务 | 仅本人 | `tenantId = userId` |
| 团队项目 | 团队成员 | Appwrite Teams 权限 |
| 团队任务 | 团队成员 | Appwrite Teams 权限 |

## 项目管理

### 项目创建流程

```mermaid
graph TD
    A[用户填写项目信息] --> B[验证必填字段]
    B -->|验证失败| C[显示错误信息]
    B -->|验证通过| D[设置租户ID]
    D --> E[创建项目记录]
    E --> F[刷新项目列表]
    F --> G[显示成功消息]
```

### 项目数据结构

```dart
class Project {
  final String id;
  final String name;
  final String? description;
  final String? projectLead;
  final DateTime? startTime;
  final DateTime? endTime;
  final List<String> members;
  final String tenantId; // 数据隔离
  final String? teamId;  // 团队项目
}
```

### 项目筛选逻辑

1. **全部项目**: 显示用户有权限的所有项目
2. **我参与的项目**: 筛选包含用户ID的项目
3. **我负责的项目**: 筛选项目负责人为当前用户的项目
4. **最近项目**: 按创建时间排序

## 任务管理

### 任务创建流程

```mermaid
graph TD
    A[选择项目] --> B[填写任务信息]
    B --> C[设置负责人]
    C --> D[设置时间范围]
    D --> E[设置优先级]
    E --> F[创建任务记录]
    F --> G[更新项目任务列表]
```

### 任务状态流转

```mermaid
stateDiagram-v2
    [*] --> 待办
    待办 --> 进行中
    进行中 --> 已完成
    进行中 --> 待办
    已完成 --> 进行中
    已完成 --> [*]
```

### 甘特图视图

- **时间轴**: 显示任务的时间范围
- **依赖关系**: 支持任务间的依赖关系
- **进度跟踪**: 实时更新任务完成状态

## 缺陷管理

### 缺陷模型扩展
- **备注字段**: `remarks` - 存储缺陷的备注信息
- **审计日志**: `auditLogs` - 记录缺陷的所有操作历史
- **操作记录**: 自动记录创建、修改、指派、状态变更、优先级变更、添加备注、删除等操作

### 缺陷详情页面功能
- **记录台账**: 显示所有操作历史记录，包括缺陷的创建、修改、更新和备注记录
- **备注管理**: 支持添加多条备注，每条备注独立存储
- **富文本编辑**: 使用Flutter Quill富文本编辑器，支持格式化文本、列表、链接等
- **操作记录**: 自动记录用户的所有操作，提供完整的审计轨迹
- **时间排序**: 所有记录按时间倒序显示，最新的记录在最上方

### 缺陷创建流程

```mermaid
graph TD
    A[用户点击新建缺陷] --> B[填写缺陷信息]
    B --> C[选择缺陷类型]
    C --> D[设置优先级]
    D --> E[分配负责人]
    E --> F[设置时间范围]
    F --> G[保存缺陷]
    G --> H[更新项目缺陷列表]
```

### 缺陷生命周期

```mermaid
graph TD
    A[创建缺陷] --> B[待处理]
    B --> C[处理中]
    C --> D[已解决]
    D --> E[已关闭]
    E -->|重新发现| F[重新打开]
    F --> C
    C -->|无法解决| G[已关闭]
```

### 缺陷类型

| 类型 | 说明 | 图标 |
|------|------|------|
| `bug` | 软件缺陷 | 🐛 |
| `enhancement` | 功能改进 | ⬆️ |
| `feature` | 新功能 | ⭐ |
| `task` | 任务 | 📋 |

### 缺陷优先级

| 优先级 | 说明 | 颜色 |
|--------|------|------|
| `low` | 低优先级 | 绿色 |
| `medium` | 中等优先级 | 黄色 |
| `high` | 高优先级 | 红色 |
| `critical` | 严重优先级 | 深红色 |

### 缺陷状态

| 状态 | 说明 | 颜色 |
|------|------|------|
| `open` | 待处理 | 灰色 |
| `inProgress` | 处理中 | 蓝色 |
| `resolved` | 已解决 | 绿色 |
| `closed` | 已关闭 | 浅灰色 |
| `reopened` | 重新打开 | 橙色 |

### 缺陷管理功能

1. **创建缺陷**: 支持创建顶级缺陷和子缺陷
2. **编辑缺陷**: 修改缺陷信息、状态、优先级等
3. **删除缺陷**: 删除不需要的缺陷
4. **筛选搜索**: 按状态、优先级、类型、负责人筛选
5. **层级管理**: 支持缺陷的父子关系

### 缺陷数据模型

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
  final int progress;
  final String? icon;
  final DefectType type;
}
```



## 状态管理

### Riverpod 架构

```dart
// 状态提供者
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>
final projectProvider = StateNotifierProvider<ProjectNotifier, AsyncValue<List<Project>>>

// 状态监听
ref.watch(authProvider)
ref.watch(projectProvider)
```

### 状态更新流程

1. **用户操作** → 触发 Notifier 方法
2. **API调用** → 调用 Appwrite 服务
3. **状态更新** → 更新 Provider 状态
4. **UI刷新** → 自动重新构建相关组件

## 错误处理

### 错误分类

1. **网络错误**: 连接超时、网络不可用
2. **认证错误**: 登录失败、会话过期
3. **权限错误**: 无权限访问资源
4. **数据错误**: 数据验证失败、重复数据

### 错误处理策略

```dart
try {
  // API调用
  final result = await apiCall();
  return result;
} catch (e) {
  if (e.toString().contains('user_already_exists')) {
    throw Exception('用户已存在');
  } else if (e.toString().contains('invalid_credentials')) {
    throw Exception('用户名或密码错误');
  } else {
    throw Exception('操作失败: $e');
  }
}
```

## 性能优化

### 数据加载策略

1. **懒加载**: 按需加载数据
2. **缓存**: 使用 Riverpod 的缓存机制
3. **分页**: 大量数据分页加载
4. **预加载**: 提前加载可能用到的数据

### 状态管理优化

```dart
// 使用 autoDispose 自动释放资源

// 使用 family 避免重复创建
final teamMembersProvider = FutureProvider.family.autoDispose<List<models.Membership>, String>
```

## 安全考虑

### 数据安全

1. **输入验证**: 所有用户输入都进行验证
2. **SQL注入防护**: 使用 Appwrite 的查询构建器
3. **XSS防护**: 前端数据转义
4. **CSRF防护**: 使用 Appwrite 的内置防护

### 权限控制

1. **最小权限原则**: 只授予必要的权限
2. **角色分离**: 区分不同用户角色
3. **资源隔离**: 确保用户只能访问自己的数据

## 部署配置

### 环境变量

```dart
// 开发环境
static const String endpoint = 'http://127.0.0.1/v1';
static const String projectId = '68ca919e0002078d9b9c';

// 生产环境
static const String endpoint = 'https://your-domain.com/v1';
static const String projectId = 'your-production-project-id';
```

### Appwrite 配置

1. **数据库权限**: 配置读写权限
2. **集合权限**: 设置集合级别的权限
3. **API密钥**: 管理API访问密钥
4. **域名配置**: 设置允许的域名

## 监控和日志

### 关键指标

1. **用户活跃度**: 日活、月活用户数
2. **功能使用率**: 各功能模块使用情况
3. **错误率**: API调用失败率
4. **响应时间**: 接口响应时间

### 日志记录

```dart
// 操作日志
print('用户登录: $userId');
print('创建项目: $projectId');
print('错误信息: $error');

// 性能日志
final stopwatch = Stopwatch()..start();
// ... 执行操作
print('操作耗时: ${stopwatch.elapsedMilliseconds}ms');
```

## 扩展性设计

### 模块化架构

1. **服务层**: `AppwriteService` 封装所有API调用
2. **状态层**: Riverpod Providers 管理状态
3. **UI层**: Flutter Widgets 展示界面
4. **数据层**: 模型类定义数据结构

### 未来扩展

1. **文件管理**: 集成 Appwrite Storage
2. **实时通信**: 集成 WebSocket
3. **移动端**: 支持 iOS/Android 原生应用
4. **API扩展**: 自定义 API 端点

---

*最后更新: 2024年12月*
*版本: 1.0.0*
