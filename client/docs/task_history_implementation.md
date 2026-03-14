# 任务历史记录功能实现

## 概述

本次更新为任务详情页面添加了历史记录功能，包括操作记录和富文本评论功能。

## 主要变更

### 1. 数据库结构更新

在 `server/manifest.yml` 中添加了 `taskHistories` 实体：

```yaml
taskHistories:
  properties:
    - { name: taskId, type: string, validation: { required: true } }
    - { name: action, type: choice, options: { values: [create, update, assign, statusChange, priorityChange, addComment, delete] }, validation: { required: true } }
    - { name: description, type: text }
    - { name: comment, type: richText }
    - { name: oldValues, type: text }
    - { name: newValues, type: text }
    - { name: createdAt, type: timestamp, validation: { required: true } }
  belongsTo:
    - tasks
    - users
```

### 2. 新增文件

#### 模型类
- `client/lib/models/task_history.dart` - 任务历史记录模型

#### 服务类
- `client/lib/services/task_history_service.dart` - 历史记录服务

#### Provider
- `client/lib/providers/task_history_provider.dart` - 历史记录状态管理

#### 组件
- `client/lib/widgets/task_history_widget.dart` - 历史记录显示组件
- `client/lib/widgets/rich_text_comment_widget.dart` - 富文本评论组件

### 3. 修改文件

#### 任务详情页面
- `client/lib/widgets/task_detail_dialog.dart`
  - 移除了子任务添加/显示模块
  - 添加了历史记录板块
  - 添加了富文本评论功能

## 功能特性

### 历史记录类型

1. **创建任务** - 记录任务创建操作
2. **更新任务** - 记录任务字段更新
3. **指派任务** - 记录任务指派变更
4. **状态变更** - 记录任务状态变化
5. **优先级变更** - 记录优先级调整
6. **添加评论** - 记录富文本评论
7. **删除任务** - 记录任务删除

### 评论功能

- 支持富文本格式的评论
- 实时显示评论内容
- 评论与历史记录集成
- 支持评论的添加和显示

### UI 改进

- 移除了子任务模块，简化了界面
- 添加了历史记录时间线显示
- 集成了评论输入和显示功能
- 优化了任务详情页面的布局

## 使用方法

### 查看历史记录

1. 打开任务详情页面
2. 在历史记录板块查看所有操作记录
3. 点击刷新按钮更新历史记录

### 添加评论

1. 在任务详情页面找到"添加评论"区域
2. 输入评论内容（支持富文本）
3. 点击"提交评论"按钮
4. 评论将自动添加到历史记录中

### 记录操作历史

系统会自动记录以下操作：
- 任务创建
- 任务更新
- 状态变更
- 优先级调整
- 任务指派
- 任务删除

## 技术实现

### 状态管理

使用 Riverpod 进行状态管理：
- `taskHistoryProvider` - 管理特定任务的历史记录
- `TaskHistoryNotifier` - 处理历史记录操作

### 数据流

1. 用户操作触发历史记录创建
2. 通过 `TaskHistoryService` 调用 API
3. 更新本地状态
4. UI 自动刷新显示

### 错误处理

- 网络请求错误处理
- 用户友好的错误提示
- 重试机制

## 注意事项

1. 确保后端 Manifest 服务已更新并重启
2. 历史记录数据会持久化存储
3. 评论内容支持富文本格式
4. 历史记录按时间倒序显示（最新的在前）

## 后续优化

1. 添加历史记录筛选功能
2. 支持历史记录导出
3. 添加更多操作类型
4. 优化富文本编辑器功能
