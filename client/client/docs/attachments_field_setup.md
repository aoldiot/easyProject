# 数据库字段添加说明

## 问题描述

在创建缺陷时遇到错误：
```
Exception: 创建缺陷失败:AppwriteException: document_invalid_structure, Invalid document structure: Unknown attribute: "attachments" （400）
```

这是因为数据库中的 `defects` 集合还没有 `attachments` 字段的定义。

## 解决方案

### 方法1：通过 Appwrite 控制台手动添加（推荐）

1. **打开 Appwrite 控制台**
   - 访问：`http://127.0.0.1`（本地开发环境）
   - 登录到项目：`68ca919e0002078d9b9c`

2. **导航到数据库**
   - 点击左侧菜单的 "Databases"
   - 选择数据库：`project_management`
   - 选择集合：`defects`

3. **添加 attachments 字段**
   - 点击 "Add Attribute" 按钮
   - 设置字段属性：
     - **Key**: `attachments`
     - **Type**: `String`
     - **Size**: `1000`（最大字符数）
     - **Required**: `false`（不是必填字段）
     - **Array**: `true`（是数组类型）
     - **Default**: `[]`（默认值为空数组）
   - 点击 "Create" 保存

4. **验证字段添加**
   - 确认 `attachments` 字段已出现在属性列表中
   - 字段状态应该显示为 "Available"

### 方法2：通过代码添加（需要修复方法名）

当前代码中的方法名不正确，需要找到 Appwrite SDK 中正确的数据库属性创建方法。

## 添加字段后的操作

1. **取消注释代码**
   - 在 `lib/models/defect.dart` 中取消注释 `attachments` 相关代码
   - 在 `lib/widgets/defect_detail_dialog.dart` 中取消注释附件显示代码

2. **测试功能**
   - 尝试创建新的缺陷
   - 检查附件上传和显示功能
   - 验证附件下载功能

## 字段规格

- **字段名**: `attachments`
- **类型**: 字符串数组
- **用途**: 存储附件文件ID列表
- **格式**: `["file_id_1", "file_id_2", ...]`
- **最大长度**: 1000字符
- **默认值**: `[]`（空数组）

## 注意事项

1. **数据迁移**: 添加字段后，现有缺陷记录的 `attachments` 字段将为空数组
2. **权限设置**: 确保用户有权限读取和写入 `attachments` 字段
3. **索引考虑**: 如果需要按附件查询，可以考虑添加索引

## 相关文件

- `lib/models/defect.dart` - 缺陷模型定义
- `lib/widgets/defect_detail_dialog.dart` - 缺陷详情显示
- `lib/widgets/attachment_display_widget.dart` - 附件显示组件
- `lib/widgets/attachment_manager.dart` - 附件管理组件

---

*创建时间: 2024年12月*
*状态: 等待数据库字段添加*
