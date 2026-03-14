# EasyProject 数据库表结构文档

## 概述

EasyProject 使用 Appwrite 作为后端服务，包含以下主要功能模块：
- 用户认证与管理
- 项目管理
- 任务管理
- 缺陷管理
- 数据隔离（基于租户ID）

## 数据库配置

- **数据库ID**: `project_management`
- **项目ID**: `68ca919e0002078d9b9c`
- **端点**: `http://127.0.0.1/v1`

## 数据表结构

### 1. users 表（用户表）

**用途**: 存储用户基本信息和扩展属性

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `$id` | string | ✅ | 用户ID（与Appwrite Auth用户ID一致） |
| `name` | string | ✅ | 用户姓名 |
| `username` | string | ✅ | 用户名（使用手机号） |
| `phone` | string | ✅ | 手机号 |
| `password` | string | ✅ | 密码（明文存储，生产环境应加密） |
| `departmentId` | string | ❌ | 部门ID（已废弃，改用Teams） |
| `avatar` | string | ❌ | 头像（存储姓名首字母） |
| `email` | string | ❌ | 邮箱地址 |
| `role` | string | ❌ | 用户角色（默认：成员） |
| `isActive` | boolean | ❌ | 是否激活（默认：true） |
| `tenantId` | string | ✅ | 租户ID（等于用户ID，用于数据隔离） |
| `createTime` | string | ✅ | 创建时间（ISO8601格式） |
| `updateTime` | string | ✅ | 更新时间（ISO8601格式） |

**索引**:
- `phone` - 唯一索引，用于手机号登录验证
- `tenantId` - 用于数据隔离查询

### 2. tenants 表（租户表）

**用途**: 存储租户信息，实现数据隔离

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `$id` | string | ✅ | 租户ID（等于用户ID） |
| `name` | string | ✅ | 租户名称 |
| `code` | string | ✅ | 租户代码（格式：PERSONAL_XXXXXXXX） |
| `description` | string | ❌ | 租户描述 |
| `isActive` | boolean | ✅ | 是否激活 |
| `createTime` | string | ✅ | 创建时间（ISO8601格式） |
| `updateTime` | string | ✅ | 更新时间（ISO8601格式） |

### 3. projects 表（项目表）

**用途**: 存储项目信息

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `$id` | string | ✅ | 项目ID |
| `name` | string | ✅ | 项目名称 |
| `description` | string | ❌ | 项目描述 |
| `projectLead` | string | ❌ | 项目负责人ID |
| `startTime` | string | ❌ | 开始时间（ISO8601格式） |
| `endTime` | string | ❌ | 结束时间（ISO8601格式） |
| `members` | array | ❌ | 项目成员ID列表 |
| `status` | string | ❌ | 项目状态 |
| `priority` | string | ❌ | 项目优先级 |
| `tenantId` | string | ✅ | 租户ID（用于数据隔离） |
| `teamId` | string | ❌ | 团队ID（用于团队项目） |
| `createTime` | string | ✅ | 创建时间（ISO8601格式） |
| `updateTime` | string | ✅ | 更新时间（ISO8601格式） |

**索引**:
- `tenantId` - 用于个人项目查询
- `teamId` - 用于团队项目查询
- `projectLead` - 用于负责人查询

### 4. tasks 表（任务表）

**用途**: 存储任务信息

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `$id` | string | ✅ | 任务ID |
| `title` | string | ✅ | 任务标题 |
| `description` | string | ❌ | 任务描述 |
| `projectId` | string | ✅ | 所属项目ID |
| `assignee` | string | ❌ | 负责人ID |
| `startTime` | string | ❌ | 开始时间（ISO8601格式） |
| `endTime` | string | ❌ | 结束时间（ISO8601格式） |
| `priority` | string | ❌ | 优先级（高/中/低） |
| `status` | string | ❌ | 任务状态（待办/进行中/已完成） |
| `tenantId` | string | ✅ | 租户ID（用于数据隔离） |
| `teamId` | string | ❌ | 团队ID（用于团队任务） |
| `createTime` | string | ✅ | 创建时间（ISO8601格式） |
| `updateTime` | string | ✅ | 更新时间（ISO8601格式） |

**索引**:
- `projectId` - 用于项目任务查询
- `assignee` - 用于个人任务查询
- `tenantId` - 用于数据隔离
- `teamId` - 用于团队任务查询

### 5. defects 表（缺陷表）

**用途**: 存储缺陷信息

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `$id` | string | ✅ | 缺陷ID |
| `defectNumber` | string | ✅ | 缺陷编号（格式：DEF-XXXXXXXX） |
| `title` | string | ✅ | 缺陷标题 |
| `description` | string | ❌ | 缺陷描述 |
| `projectId` | string | ✅ | 所属项目ID |
| `assigneeId` | string | ❌ | 负责人ID |
| `startDate` | string | ❌ | 开始时间（ISO8601格式） |
| `endDate` | string | ❌ | 结束时间（ISO8601格式） |
| `priority` | string | ❌ | 优先级（low/medium/high/critical） |
| `status` | string | ❌ | 缺陷状态（open/inProgress/resolved/closed/reopened） |
| `type` | string | ❌ | 缺陷类型（bug/enhancement/feature/task） |
| `parentDefectId` | string | ❌ | 父缺陷ID（用于子缺陷） |
| `subtaskIds` | array | ❌ | 子缺陷ID列表 |
| `progress` | integer | ❌ | 进度（0-100） |
| `icon` | string | ❌ | 图标 |
| `auditLogs` | string[] | ❌ | 审计日志列表（字符串数组，最大10000字符） |

### defect_remarks（缺陷备注表）

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `$id` | string | ✅ | 主键ID |
| `defectId` | string | ✅ | 关联的缺陷ID |
| `content` | string | ✅ | 备注内容（支持富文本，最大5000字符） |
| `userId` | string | ✅ | 创建用户ID |
| `userName` | string | ✅ | 创建用户名 |
| `createTime` | datetime | ✅ | 创建时间 |
| `tenantId` | string | ✅ | 租户ID |
| `tenantId` | string | ✅ | 租户ID（用于数据隔离） |
| `teamId` | string | ❌ | 团队ID（用于团队缺陷） |
| `createTime` | string | ✅ | 创建时间（ISO8601格式） |
| `updateTime` | string | ✅ | 更新时间（ISO8601格式） |

**索引**:
- `projectId` - 用于项目缺陷查询
- `assigneeId` - 用于个人缺陷查询
- `tenantId` - 用于数据隔离
- `teamId` - 用于团队缺陷查询
- `type` - 用于缺陷类型筛选
- `status` - 用于缺陷状态筛选
- `priority` - 用于缺陷优先级筛选

### 6. departments 表（部门表）

**状态**: ⚠️ **已废弃** - 改用 Appwrite 原生 Teams

**用途**: 原用于存储部门信息，现已迁移到 Teams 系统

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `$id` | string | ✅ | 部门ID |
| `name` | string | ✅ | 部门名称 |
| `parentId` | string | ❌ | 上级部门ID |
| `level` | integer | ✅ | 部门层级 |
| `userIds` | array | ❌ | 部门用户ID列表 |
| `tenantId` | string | ✅ | 租户ID |
| `createTime` | string | ✅ | 创建时间 |
| `updateTime` | string | ✅ | 更新时间 |


## 数据隔离策略

### 租户隔离

1. **个人数据**: `tenantId = userId`
   - 用户只能访问自己的个人数据
   - 包括个人项目、个人任务等


### 查询策略

```dart
// 个人数据查询
Query.equal('tenantId', userId)

// 团队数据查询
Query.equal('teamId', teamId)

// 组合查询（个人 + 团队数据）
List<String> queries = [
  Query.equal('tenantId', userId),
  Query.equal('teamId', teamId1),
  Query.equal('teamId', teamId2),
  // ... 更多团队ID
];
```

## 认证流程

### 用户注册

1. 检查手机号是否已存在
2. 创建 Appwrite Auth 用户（使用虚拟邮箱）
3. 创建个人租户记录
4. 创建用户详细信息记录

### 用户登录

1. 使用手机号 + 密码登录
2. 通过虚拟邮箱进行认证
3. 获取用户会话信息

### 会话管理

- 使用 Appwrite 原生会话管理
- 支持自动刷新
- 登出时清除所有会话

## 安全考虑

### 当前实现

1. **密码存储**: 明文存储（开发环境）
2. **数据隔离**: 基于租户ID和团队关系
3. **API安全**: 使用 Appwrite 内置权限控制

### 生产环境建议

1. **密码加密**: 使用强加密算法
2. **HTTPS**: 启用SSL/TLS
3. **API密钥**: 使用环境变量管理
4. **权限控制**: 细化权限粒度
5. **审计日志**: 记录关键操作

## 迁移说明

### 从部门系统到团队系统

1. **已移除**:
   - `departments` 表相关操作
   - 部门层级管理
   - 部门用户关联


3. **保持不变**:
   - 用户认证流程
   - 项目/任务管理
   - 数据隔离策略

## 开发环境配置

### Appwrite 设置

1. **项目配置**:
   ```dart
   static const String projectId = '68ca919e0002078d9b9c';
   static const String endpoint = 'http://127.0.0.1/v1';
   static const String databaseId = 'project_management';
   ```

2. **自签名证书**: 开发环境启用 `setSelfSigned(status: true)`

3. **权限设置**: 确保数据库和集合权限正确配置

### 数据库初始化

1. 创建数据库 `project_management`
2. 创建集合：`users`, `tenants`, `projects`, `tasks`, `defects`
3. 配置集合属性（字段类型、必填等）
4. 设置索引（用于查询优化）
5. 配置权限（读写权限）

## 维护说明

### 定期任务

1. **数据清理**: 清理过期会话和临时数据
2. **索引优化**: 根据查询模式调整索引
3. **权限审计**: 定期检查权限配置
4. **备份**: 定期备份重要数据

### 监控指标

1. **用户活跃度**: 登录频率、操作次数
2. **数据增长**: 各表数据量趋势
3. **性能指标**: 查询响应时间
4. **错误率**: API调用失败率

---

*最后更新: 2024年12月*
*版本: 1.0.0*
