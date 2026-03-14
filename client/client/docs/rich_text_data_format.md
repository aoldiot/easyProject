# 富文本数据格式说明

## 📋 新的数据格式（SimpleRichEditor）

使用 `SimpleRichEditor` 保存的内容是 JSON 格式：

```json
{
  "text": "这是文本内容",
  "images": [
    "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
    "data:image/png;base64,iVBORw0KGgoAAAA..."
  ]
}
```

### 字段说明

| 字段 | 类型 | 说明 |
|------|------|------|
| `text` | String | 纯文本内容 |
| `images` | Array<String> | Base64编码的图片数组（Data URL格式） |

## 🎨 显示组件

### 1. SimpleRichDisplay

用于显示 SimpleRichEditor 保存的内容，**自动解析并渲染Base64图片**。

```dart
SimpleRichDisplay(
  content: history.comment, // JSON格式字符串
)
```

**功能**：
- ✅ 自动解析JSON
- ✅ 显示文本内容
- ✅ 将Base64图片转换为Image.memory显示
- ✅ 图片以100x100缩略图形式展示
- ✅ 兼容纯文本（如果JSON解析失败）

### 2. 数据流程

```
用户输入
  ↓
SimpleRichEditor
  ↓
保存为JSON
{
  "text": "...",
  "images": ["data:image/...", ...]
}
  ↓
存储到数据库
  ↓
从数据库读取
  ↓
SimpleRichDisplay
  ↓
解析JSON
  ↓
显示文本 + Base64图片
```

## 🔧 使用场景

### 历史记录显示

在 `task_history_widget.dart` 中：

```dart
// 评论内容会自动显示文本和图片
SimpleRichTextDisplay(
  content: history.comment!, // 自动解析Base64图片
  style: const TextStyle(fontSize: 13, height: 1.4),
)
```

### 任务描述显示

显示任务或缺陷的描述：

```dart
SimpleRichDisplay(
  content: task.description,
)
```

### 评论显示

显示用户添加的评论：

```dart
SimpleRichDisplay(
  content: comment.content,
)
```

## 📊 数据示例

### 示例1: 只有文本

```json
{
  "text": "这是一个任务描述",
  "images": []
}
```

**显示效果**：
```
这是一个任务描述
```

### 示例2: 文本 + 1张图片

```json
{
  "text": "发现了一个bug，截图如下：",
  "images": [
    "data:image/png;base64,iVBORw0KGgo..."
  ]
}
```

**显示效果**：
```
发现了一个bug，截图如下：

[图片缩略图]
```

### 示例3: 文本 + 多张图片

```json
{
  "text": "UI改进建议",
  "images": [
    "data:image/jpeg;base64,/9j/4AAQ...",
    "data:image/png;base64,iVBORw0KG...",
    "data:image/jpeg;base64,/9j/4AAQ..."
  ]
}
```

**显示效果**：
```
UI改进建议

[图片1] [图片2] [图片3]
```

## 🔄 兼容性

### 旧数据格式

如果数据库中有旧的Quill Delta格式数据，`SimpleRichDisplay` 会：

1. 尝试解析为JSON
2. 如果失败，作为纯文本显示
3. **不会报错或崩溃**

### 迁移建议

**不需要迁移旧数据！** 

- 旧数据会作为纯文本显示
- 新创建/编辑的内容使用新格式
- 两种格式可以共存

## 🎯 优势

| 特性 | 旧格式 (Quill Delta) | 新格式 (JSON + Base64) |
|------|---------------------|----------------------|
| 复杂度 | 🔴 高 | 🟢 低 |
| 图片存储 | ⚠️ 需要URL | ✅ Base64嵌入 |
| 可靠性 | ⚠️ URL可能失效 | ✅ 永久保存 |
| 显示稳定性 | 🔴 容易崩溃 | ✅ 绝对稳定 |
| 数据大小 | 🟢 小（只存URL） | ⚠️ 较大（Base64） |
| 网络依赖 | 🔴 需要加载图片 | ✅ 无需网络 |

## 💡 最佳实践

### 1. 限制图片大小

在 `SimpleRichEditor` 中已自动压缩：
- 最大尺寸: 1200x1200
- 质量: 80%
- 文件限制: 5MB

### 2. 批量图片

用户可以一次上传多张图片，编辑器会自动：
- 压缩每张图片
- 转换为Base64
- 添加到images数组

### 3. 性能优化

Base64图片会被Image.memory高效解码和缓存。

## 🐛 故障排除

### 问题1: 图片不显示

**可能原因**：JSON格式错误

**解决方法**：
```dart
// SimpleRichDisplay会自动处理错误
// 如果JSON解析失败，会显示为纯文本
```

### 问题2: 图片显示为破损

**可能原因**：Base64数据损坏

**解决方法**：
```dart
// SimpleRichDisplay有errorBuilder
// 会显示broken_image图标
```

### 问题3: 历史记录显示Base64字符串

**已修复！** 使用 `SimpleRichDisplay` 组件会自动解析并渲染图片。

## ✅ 更新清单

- [x] 创建 SimpleRichEditor 编辑器
- [x] 创建 SimpleRichDisplay 显示组件  
- [x] 更新所有对话框使用新编辑器
- [x] 更新历史记录显示
- [x] Base64图片自动渲染
- [x] 压缩图片优化存储
- [x] 错误处理和兼容性

