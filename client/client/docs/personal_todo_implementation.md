# 个人待办功能实现说明

## 功能概述

个人待办功能允许用户查看和管理分配给自己的任务和缺陷。该功能支持：

- 查询当前登录用户的个人任务（从 `tasks` 表）
- 查询当前登录用户的个人缺陷（从 `defects` 表）
- 支持团队数据隔离（个人数据 + 团队数据）
- 统一的待办事项展示和筛选

## 核心组件

### 1. PersonalTodoProvider

位置：`lib/providers/personal_todo_provider.dart`

**主要功能：**
- `loadPersonalTodos(userId)` - 加载个人待办（仅个人数据）
- `loadPersonalTodosWithIsolation(userId)` - 加载个人待办（支持团队隔离）
- `refreshPersonalTodos(userId)` - 刷新个人待办

**查询逻辑：**

#### 个人任务查询
```dart
// 查询条件：
- assigneeId = userId (分配给当前用户)
- tenantId = userId (个人租户数据)
- status != 'done' (排除已完成的任务)
- 按 startDate 倒序排列
```

#### 个人缺陷查询
```dart
// 查询条件：
- assigneeId = userId (分配给当前用户)
- tenantId = userId (个人租户数据)
- status != 'closed' (排除已关闭的缺陷)
- 按 startDate 倒序排列
```

#### 团队数据隔离查询
```dart
// 个人数据：tenant_id = userId
// 团队数据：team_id IN (用户加入的团队ID列表)
// 去重处理：使用 Set 避免重复数据
```

### 2. PersonalTodoData 数据模型

**属性：**
- `tasks: List<Task>` - 任务列表
- `defects: List<Defect>` - 缺陷列表

**方法：**
- `allTodos` - 获取所有待办事项（任务+缺陷），按优先级和时间排序
- `totalTasks` - 任务总数
- `totalDefects` - 缺陷总数
- `totalTodos` - 待办总数
- `urgentTodos` - 紧急待办数量
- `highPriorityTodos` - 高优先级待办数量

### 3. PersonalTodoItem 统一模型

**属性：**
- `id` - 唯一标识
- `title` - 标题
- `description` - 描述
- `priority` - 优先级（统一映射）
- `status` - 状态（统一映射）
- `type` - 类型（task/defect）
- `progress` - 进度
- `projectId` - 项目ID
- `createdAt` - 创建时间
- `dueDate` - 截止时间

**工厂方法：**
- `PersonalTodoItem.task(Task)` - 从任务创建
- `PersonalTodoItem.defect(Defect)` - 从缺陷创建

### 4. 优先级和状态映射

#### 优先级映射
- `TaskPriority` → `TodoPriority`
- `DefectPriority` → `TodoPriority`
- `DefectPriority.critical` → `TodoPriority.urgent`

#### 状态映射
- `TaskStatus` → `TodoStatus`
- `DefectStatus` → `TodoStatus`
- `DefectStatus.open/reopened` → `TodoStatus.todo`
- `DefectStatus.resolved/closed` → `TodoStatus.completed`

### 5. PersonalTodoScreen 界面

位置：`lib/screens/personal_todo_screen.dart`

**功能：**
- 显示个人待办列表
- 搜索和筛选功能
- 统计信息展示
- 下拉刷新
- 点击查看详情

**筛选功能：**
- 按类型筛选（全部/任务/缺陷）
- 按状态筛选
- 按优先级筛选
- 搜索关键词

## 使用方式

### 1. 在 Provider 中加载数据

```dart
// 获取当前用户ID
final userId = ref.read(currentUserIdProvider);

// 加载个人待办（支持团队隔离）
ref.read(personalTodoProvider.notifier).loadPersonalTodosWithIsolation(userId);
```

### 2. 在 Widget 中监听数据

```dart
// 监听个人待办数据
final personalTodosAsync = ref.watch(currentUserPersonalTodosProvider);

// 监听筛选后的待办列表
final filteredTodos = ref.watch(filteredPersonalTodosProvider);
```

### 3. 筛选和搜索

```dart
// 设置搜索关键词
ref.read(personalTodoSearchKeywordProvider.notifier).state = '关键词';

// 设置类型筛选
ref.read(personalTodoFilterTypeProvider.notifier).state = TodoType.task;

// 设置状态筛选
ref.read(personalTodoFilterStatusProvider.notifier).state = TodoStatus.todo;
```

## 测试

位置：`test/personal_todo_test.dart`

**测试覆盖：**
- PersonalTodoData 数据模型测试
- PersonalTodoItem 统一模型测试
- 优先级和状态映射测试
- 颜色扩展测试

运行测试：
```bash
flutter test test/personal_todo_test.dart
```

## 数据库表结构

### tasks 表
- `assigneeId` - 分配给的用户ID
- `tenantId` - 租户ID（个人数据隔离）
- `teamId` - 团队ID（团队数据隔离）
- `status` - 任务状态
- `startDate` - 开始时间
- `endDate` - 结束时间

### defects 表
- `assigneeId` - 分配给的用户ID
- `tenantId` - 租户ID（个人数据隔离）
- `teamId` - 团队ID（团队数据隔离）
- `status` - 缺陷状态
- `startDate` - 开始时间
- `endDate` - 结束时间

## 注意事项

1. **数据隔离**：个人数据使用 `tenantId = userId`
2. **字段映射**：Task.assignee 对应数据库的 assigneeId 字段
3. **状态筛选**：任务排除已完成（done），缺陷排除已关闭（closed）
4. **排序规则**：按优先级（紧急→高→中→低）和时间（最新在前）排序
5. **错误处理**：查询失败时返回空列表，不影响其他功能
6. **性能优化**：并行查询任务和缺陷，减少等待时间

## 已知问题

1. **teamId 字段不存在**：tasks 和 defects 表中没有 teamId 字段，团队数据隔离功能暂时不可用
2. **团队数据查询**：如果需要查询团队数据，需要通过项目关联查询
3. **数据不一致问题**：
   - **tasks 表**：`assigneeId` 存储的是用户名（如"张三"）而不是用户ID
   - **defects 表**：`assigneeId` 存储的是用户ID，但 `tenantId` 是 "default_tenant" 而不是用户ID
4. **当前解决方案**：
   - 任务查询：只使用 `tenantId` 过滤，不依赖 `assigneeId`
   - 缺陷查询：只使用 `assigneeId` 过滤，不依赖 `tenantId`

## 调试信息

查询时会输出详细的调试信息：
- 租户下的总任务/缺陷数量
- 分配给用户的任务/缺陷数量
- 每个文档的详细信息

## 测试工具

可以使用 `test_personal_todo.dart` 文件进行独立测试：
```bash
flutter run test_personal_todo.dart
```
