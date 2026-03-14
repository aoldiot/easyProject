# 超简单富文本编辑器使用指南

## ✅ 特点

- **超级简单**: 文本框 + 图片列表，没有复杂的富文本库
- **绝对稳定**: 不会有widget状态错误
- **Base64存储**: 图片直接嵌入，无需服务器
- **多种上传方式**: 
  - ✅ 从文件选择器上传
  - ✅ 拍照上传
  - ✅ 剪贴板粘贴
- **自动压缩**: 图片自动压缩到1200x1200
- **实时预览**: 所见即所得

## 📦 使用方法

### 1. 编辑器组件

```dart
import 'package:easyproject/widgets/simple_rich_editor.dart';

// 在任何地方使用
String _content = '';

SimpleRichEditor(
  initialContent: _content,
  placeholder: '输入内容...',
  height: 400,
  onChanged: (newContent) {
    setState(() {
      _content = newContent;
    });
  },
)
```

### 2. 显示组件

```dart
// 显示内容
SimpleRichDisplay(
  content: _content,
)
```

## 🎯 替换现有编辑器

### 之前使用 EnhancedRichTextEditor

```dart
// 旧代码
final _controller = QuillController.basic();

EnhancedRichTextEditor(
  controller: _controller,
  height: 400,
)
```

### 现在使用 SimpleRichEditor

```dart
// 新代码
String _comment = '';

SimpleRichEditor(
  initialContent: _comment,
  height: 400,
  onChanged: (content) {
    setState(() {
      _comment = content;
    });
  },
)
```

## 💾 数据格式

编辑器保存的数据是JSON格式：

```json
{
  "text": "这是文本内容",
  "images": [
    "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
    "data:image/png;base64,iVBORw0KGgoAAAA..."
  ]
}
```

## 🔧 功能说明

### 上传图片
点击📷图标，选择一张或多张图片：
- 支持 JPG、PNG、GIF、WebP
- 自动压缩到1200x1200
- 最大5MB

### 拍照
点击📸图标，直接拍照上传

### 粘贴图片
1. 复制图片到剪贴板
2. 点击📋图标
3. 图片自动添加

### 删除图片
点击图片右上角的 ❌ 按钮

## 📝 完整示例

```dart
import 'package:flutter/material.dart';
import 'package:easyproject/widgets/simple_rich_editor.dart';

class CommentPage extends StatefulWidget {
  @override
  _CommentPageState createState() => _CommentPageState();
}

class _CommentPageState extends State<CommentPage> {
  String _comment = '';

  void _saveComment() {
    // 保存到数据库
    print('保存评论: $_comment');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('添加评论')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // 编辑器
            SimpleRichEditor(
              initialContent: _comment,
              placeholder: '写点什么...',
              height: 300,
              onChanged: (content) {
                setState(() {
                  _comment = content;
                });
              },
            ),
            
            SizedBox(height: 16),
            
            // 保存按钮
            ElevatedButton(
              onPressed: _saveComment,
              child: Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## 🎨 自定义样式

可以通过修改 `simple_rich_editor.dart` 来自定义：

- 工具栏颜色
- 图片大小
- 压缩质量
- 最大文件大小

## ⚡ 优势对比

| 功能 | flutter_quill | SimpleRichEditor |
|------|--------------|------------------|
| 稳定性 | ⚠️ 有widget错误 | ✅ 绝对稳定 |
| 图片上传 | ⚠️ 复杂 | ✅ 简单 |
| Base64支持 | ❌ 需要改造 | ✅ 原生支持 |
| 学习成本 | 🔴 高 | 🟢 低 |
| 代码量 | 🔴 多 | 🟢 少 |
| 维护性 | ⚠️ 依赖第三方 | ✅ 完全可控 |

## 🚀 立即开始

1. 文件已创建: `lib/widgets/simple_rich_editor.dart`
2. 在任何需要富文本的地方使用
3. 不需要额外配置
4. 开箱即用！

