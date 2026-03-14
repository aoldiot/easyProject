# EasyProject API 接口文档

## 概述

EasyProject 基于 Appwrite 构建，提供完整的项目管理、任务管理和团队协作功能。本文档详细描述了所有可用的 API 接口。

## 基础配置

```dart
// Appwrite 配置
static const String projectId = '68ca919e0002078d9b9c';
static const String endpoint = 'http://127.0.0.1/v1';
static const String databaseId = 'project_management';
```

## 认证接口

### 用户注册

**接口**: `POST /account`

**描述**: 创建新用户账户

**请求参数**:
```dart
{
  "userId": "string",      // 用户ID（自动生成）
  "email": "string",       // 邮箱（格式：手机号@easyproject.local）
  "password": "string",    // 密码（最少6位）
  "name": "string"         // 用户姓名
}
```

**响应**:
```dart
{
  "$id": "string",
  "name": "string",
  "registration": "string",
  "email": "string",
  "emailVerification": false,
  "prefs": {}
}
```

**错误码**:
- `user_already_exists`: 用户已存在
- `invalid_password`: 密码格式不正确

### 用户登录

**接口**: `POST /account/sessions/email`

**描述**: 通过手机号登录

**请求参数**:
```dart
{
  "email": "string",       // 虚拟邮箱（手机号@easyproject.local）
  "password": "string"     // 密码
}
```

**响应**:
```dart
{
  "$id": "string",
  "userId": "string",
  "provider": "email",
  "providerUid": "string",
  "providerAccessToken": "string",
  "providerRefreshToken": "string",
  "providerAccessTokenExpiry": "string",
  "current": true
}
```

### 用户登出

**接口**: `DELETE /account/sessions/current`

**描述**: 登出当前用户

**响应**: `{}`

### 获取当前用户

**接口**: `GET /account`

**描述**: 获取当前登录用户信息

**响应**:
```dart
{
  "$id": "string",
  "name": "string",
  "registration": "string",
  "email": "string",
  "emailVerification": false,
  "prefs": {}
}
```




## 项目管理接口

### 创建项目

**接口**: `POST /databases/{databaseId}/collections/projects/documents`

**描述**: 创建新项目

**请求参数**:
```dart
{
  "documentId": "string",  // 文档ID（自动生成）
  "data": {
    "name": "string",              // 项目名称
    "description": "string",       // 项目描述（可选）
    "projectLead": "string",       // 项目负责人ID（可选）
    "startTime": "string",         // 开始时间（ISO8601格式）
    "endTime": "string",           // 结束时间（ISO8601格式）
    "members": ["string"],         // 成员ID列表
    "status": "string",            // 项目状态
    "priority": "string",          // 优先级
    "tenantId": "string",          // 租户ID（数据隔离）
    "teamId": "string"             // 团队ID（团队项目）
  }
}
```

**响应**:
```dart
{
  "$id": "string",
  "$createdAt": "string",
  "$updatedAt": "string",
  "data": {
    "name": "string",
    "description": "string",
    // ... 其他字段
  }
}
```

### 获取项目列表

**接口**: `GET /databases/{databaseId}/collections/projects/documents`

**描述**: 获取项目列表

**查询参数**:
- `queries`: 查询条件数组
- `limit`: 限制返回数量
- `offset`: 偏移量

**示例查询**:
```dart
// 个人项目
Query.equal('tenantId', userId)

// 团队项目
Query.equal('teamId', teamId)

// 组合查询
[
  Query.equal('tenantId', userId),
  Query.equal('teamId', teamId1),
  Query.equal('teamId', teamId2)
]
```

**响应**:
```dart
{
  "sum": 1,
  "documents": [
    {
      "$id": "string",
      "$createdAt": "string",
      "$updatedAt": "string",
      "data": {
        "name": "string",
        "description": "string",
        // ... 其他字段
      }
    }
  ]
}
```

### 更新项目

**接口**: `PATCH /databases/{databaseId}/collections/projects/documents/{documentId}`

**描述**: 更新项目信息

**请求参数**:
```dart
{
  "data": {
    "name": "string",              // 更新的字段
    "description": "string",
    // ... 其他需要更新的字段
  }
}
```

### 删除项目

**接口**: `DELETE /databases/{databaseId}/collections/projects/documents/{documentId}`

**描述**: 删除项目

**响应**: `{}`

## 任务管理接口

### 创建任务

**接口**: `POST /databases/{databaseId}/collections/tasks/documents`

**描述**: 创建新任务

**请求参数**:
```dart
{
  "documentId": "string",  // 文档ID（自动生成）
  "data": {
    "title": "string",             // 任务标题
    "description": "string",       // 任务描述（可选）
    "projectId": "string",         // 所属项目ID
    "assignee": "string",          // 负责人ID（可选）
    "startTime": "string",         // 开始时间（ISO8601格式）
    "endTime": "string",           // 结束时间（ISO8601格式）
    "priority": "string",          // 优先级（高/中/低）
    "status": "string",            // 任务状态（待办/进行中/已完成）
    "tenantId": "string",          // 租户ID（数据隔离）
    "teamId": "string"             // 团队ID（团队任务）
  }
}
```

### 获取任务列表

**接口**: `GET /databases/{databaseId}/collections/tasks/documents`

**描述**: 获取任务列表

**查询参数**:
- `queries`: 查询条件数组
- `limit`: 限制返回数量
- `offset`: 偏移量

**示例查询**:
```dart
// 项目任务
Query.equal('projectId', projectId)

// 个人任务
Query.equal('assignee', userId)

// 按状态筛选
Query.equal('status', '进行中')

// 按优先级筛选
Query.equal('priority', '高')
```

### 更新任务

**接口**: `PATCH /databases/{databaseId}/collections/tasks/documents/{documentId}`

**描述**: 更新任务信息

### 删除任务

**接口**: `DELETE /databases/{databaseId}/collections/tasks/documents/{documentId}`

**描述**: 删除任务

## 缺陷管理接口

### 创建缺陷

**接口**: `POST /databases/{databaseId}/collections/defects/documents`

**描述**: 创建新缺陷

**请求参数**:
```dart
{
  "documentId": "string",  // 文档ID（自动生成）
  "data": {
    "defectNumber": "string",      // 缺陷编号（格式：DEF-XXXXXXXX）
    "title": "string",             // 缺陷标题
    "description": "string",       // 缺陷描述（可选）
    "projectId": "string",         // 所属项目ID
    "assigneeId": "string",        // 负责人ID（可选）
    "startDate": "string",         // 开始时间（ISO8601格式）
    "endDate": "string",           // 结束时间（ISO8601格式）
    "priority": "string",          // 优先级（low/medium/high/critical）
    "status": "string",            // 缺陷状态（open/inProgress/resolved/closed/reopened）
    "type": "string",              // 缺陷类型（bug/enhancement/feature/task）
    "parentDefectId": "string",    // 父缺陷ID（可选）
    "subtaskIds": ["string"],      // 子缺陷ID列表
    "progress": 0,                 // 进度（0-100）
    "icon": "string",              // 图标（可选）
    "remarks": "string",           // 备注内容
    "auditLogs": [],               // 审计日志列表
    "tenantId": "string",          // 租户ID（数据隔离）
    "teamId": "string"             // 团队ID（团队缺陷）
  }
}
```

### 获取缺陷列表

**接口**: `GET /databases/{databaseId}/collections/defects/documents`

**描述**: 获取缺陷列表

**查询参数**:
- `queries`: 查询条件数组
- `limit`: 限制返回数量
- `offset`: 偏移量

**示例查询**:
```dart
// 项目缺陷
Query.equal('projectId', projectId)

// 个人缺陷
Query.equal('assigneeId', userId)

// 按状态筛选
Query.equal('status', 'open')

// 按优先级筛选
Query.equal('priority', 'high')

// 按类型筛选
Query.equal('type', 'bug')
```

### 更新缺陷

**接口**: `PATCH /databases/{databaseId}/collections/defects/documents/{documentId}`

**描述**: 更新缺陷信息

### 创建缺陷备注

**接口**: `POST /databases/{databaseId}/collections/defect_remarks/documents`

**描述**: 为缺陷创建新的备注记录

**请求参数**:
```dart
{
  "documentId": "string",           // 备注ID
  "data": {
    "defectId": "string",           // 缺陷ID
    "content": "string",            // 备注内容（支持富文本格式）
    "userId": "string",             // 用户ID
    "userName": "string",           // 用户名
    "createTime": "string",         // 创建时间（ISO8601格式）
    "tenantId": "string"            // 租户ID
  }
}
```

### 获取缺陷备注列表

**接口**: `GET /databases/{databaseId}/collections/defect_remarks/documents`

**描述**: 获取指定缺陷的所有备注

**查询参数**:
```dart
{
  "queries": [
    "equal(\"defectId\", \"defect_id\")",
    "equal(\"tenantId\", \"tenant_id\")",
    "orderDesc(\"createTime\")"
  ]
}
```

### 删除缺陷备注

**接口**: `DELETE /databases/{databaseId}/collections/defect_remarks/documents/{documentId}`

**描述**: 删除指定的缺陷备注

**路径参数**:
- `documentId`: 备注ID

**富文本编辑器功能**:
- 支持粗体、斜体、下划线等文本格式化
- 支持有序列表和无序列表
- 支持代码块和引用
- 支持链接插入
- 支持撤销和重做操作

### 添加审计日志

**接口**: `PATCH /databases/{databaseId}/collections/defects/documents/{documentId}`

**描述**: 为缺陷添加审计日志记录

**请求参数**:
```dart
{
  "data": {
    "auditLogs": [                 // 更新的审计日志列表（JSON字符串数组）
      "{\"id\":\"string\",\"userId\":\"string\",\"userName\":\"string\",\"action\":\"string\",\"description\":\"string\",\"timestamp\":\"string\",\"oldValues\":{},\"newValues\":{}}"
    ]
  }
}
```

**审计日志JSON格式**:
```json
{
  "id": "string",            // 日志ID
  "userId": "string",         // 操作用户ID
  "userName": "string",       // 操作用户姓名
  "action": "string",        // 操作类型（create/update/assign/statusChange/priorityChange/addRemark/delete）
  "description": "string",   // 操作描述
  "timestamp": "string",      // 操作时间（ISO8601格式）
  "oldValues": {},           // 变更前的值（可选）
  "newValues": {}            // 变更后的值（可选）
}
```

### 删除缺陷

**接口**: `DELETE /databases/{databaseId}/collections/defects/documents/{documentId}`

**描述**: 删除缺陷

## 用户管理接口

### 获取用户列表

**接口**: `GET /databases/{databaseId}/collections/users/documents`

**描述**: 获取用户列表

**查询参数**:
- `queries`: 查询条件数组
- `limit`: 限制返回数量
- `offset`: 偏移量

**示例查询**:
```dart
// 按租户筛选
Query.equal('tenantId', tenantId)

// 按角色筛选
Query.equal('role', '管理员')

// 按状态筛选
Query.equal('isActive', true)
```

### 更新用户信息

**接口**: `PATCH /databases/{databaseId}/collections/users/documents/{documentId}`

**描述**: 更新用户信息

**请求参数**:
```dart
{
  "data": {
    "name": "string",              // 用户姓名
    "phone": "string",             // 手机号
    "avatar": "string",            // 头像
    "role": "string",              // 角色
    "isActive": true               // 是否激活
  }
}
```

## 数据隔离查询

### 个人数据查询

```dart
// 个人项目
Query.equal('tenantId', userId)

// 个人任务
Query.equal('tenantId', userId)

// 个人用户信息
Query.equal('tenantId', userId)
```

### 团队数据查询

```dart
// 团队项目
Query.equal('teamId', teamId)

// 团队任务
Query.equal('teamId', teamId)
```

### 组合查询

```dart
// 个人 + 团队数据
List<String> queries = [
  Query.equal('tenantId', userId),
  ...teamIds.map((id) => Query.equal('teamId', id))
];
```

## 错误处理

### 常见错误码

| 错误码 | 描述 | 解决方案 |
|--------|------|----------|
| `user_already_exists` | 用户已存在 | 使用不同的手机号注册 |
| `invalid_credentials` | 认证失败 | 检查用户名和密码 |
| `document_not_found` | 文档不存在 | 检查文档ID是否正确 |
| `collection_not_found` | 集合不存在 | 检查集合名称 |
| `general_unauthorized_scope` | 权限不足 | 检查用户权限 |
| `general_unauthorized` | 未授权 | 用户需要登录 |

### 错误响应格式

```dart
{
  "message": "string",     // 错误消息
  "code": 400,             // HTTP状态码
  "type": "general_error"  // 错误类型
}
```

## 权限控制

### 数据库权限

1. **读取权限**: 用户只能读取自己的数据和团队数据
2. **写入权限**: 用户只能修改自己的数据
3. **删除权限**: 用户只能删除自己的数据

### 团队权限

1. **团队创建**: 所有用户都可以创建团队
2. **成员邀请**: 只有团队成员可以邀请新成员
3. **角色管理**: 只有管理员可以修改成员角色
4. **团队删除**: 只有团队创建者可以删除团队

## 性能优化

### 查询优化

1. **使用索引**: 为常用查询字段创建索引
2. **限制结果**: 使用 `limit` 和 `offset` 分页
3. **选择字段**: 只查询需要的字段
4. **缓存结果**: 使用 Riverpod 缓存机制

### 批量操作

```dart
// 批量创建文档
final documents = await _databases.createDocuments(
  databaseId: databaseId,
  collectionId: collectionId,
  documents: documentList,
);
```

## 开发环境配置

### Appwrite 本地开发

1. **启动服务**: `docker-compose up -d`
2. **访问控制台**: `http://localhost:80`
3. **API端点**: `http://127.0.0.1/v1`
4. **自签名证书**: 开发环境启用

### 环境变量

```dart
// 开发环境
static const String endpoint = 'http://127.0.0.1/v1';
static const bool selfSigned = true;

// 生产环境
static const String endpoint = 'https://your-domain.com/v1';
static const bool selfSigned = false;
```

## 测试接口

### 单元测试

```dart
// 测试用户注册
test('should register user successfully', () async {
  final result = await appwriteService.register(
    name: 'Test User',
    phone: '13800138000',
    password: '123456',
  );
  expect(result.name, 'Test User');
});

// 测试项目创建
test('should create project successfully', () async {
  final result = await appwriteService.createProject({
    'name': 'Test Project',
    'description': 'Test Description',
  });
  expect(result.data['name'], 'Test Project');
});
```

### 集成测试

```dart
// 测试完整流程
testWidgets('should complete project creation flow', (tester) async {
  // 1. 用户登录
  await tester.pumpWidget(MyApp());
  await tester.enterText(find.byKey(Key('phone')), '13800138000');
  await tester.enterText(find.byKey(Key('password')), '123456');
  await tester.tap(find.byKey(Key('login')));
  await tester.pumpAndSettle();

  // 2. 创建项目
  await tester.tap(find.byKey(Key('create_project')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(Key('project_name')), 'Test Project');
  await tester.tap(find.byKey(Key('save_project')));
  await tester.pumpAndSettle();

  // 3. 验证结果
  expect(find.text('Test Project'), findsOneWidget);
});
```

---

*最后更新: 2024年12月*
*版本: 1.0.0*
