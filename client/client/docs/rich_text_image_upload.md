# 富文本编辑器图片上传功能改进

## 📅 更新日期
2025-10-02

## 🎯 改进目标
重写富文本编辑器的图片上传逻辑，采用**双重方案**：优先上传到Manifest服务器，失败时自动使用Base64编码存储。

## 📋 实现方案

### 1. 上传流程

```
用户选择图片
    ↓
检查文件（大小、格式）
    ↓
压缩图片（1920x1080, 85%质量）
    ↓
方案1: 尝试上传到Manifest服务器
    ├─ 成功 → 使用服务器返回的URL
    └─ 失败 ↓
方案2: 使用Base64编码
    └─ 转换为Data URL（data:image/jpeg;base64,...）
    ↓
插入到富文本编辑器
```

### 2. 技术细节

#### Manifest API配置
根据[官方文档](https://manifest.build/docs/upload)：

**API端点**: `POST /api/upload/image`

**请求格式**:
```http
Content-Type: multipart/form-data

字段:
- image: (binary) 图片二进制数据
- entity: task-histories
- property: commentImages
```

**响应格式**:
```json
{
  "medium": "http://localhost:1111/task-histories/commentImages/Oct2024/xxx-medium.jpg",
  "thumbnail": "http://localhost:1111/task-histories/commentImages/Oct2024/xxx-thumbnail.jpg"
}
```

#### Base64方案
当服务器上传失败时，自动将图片转换为Base64 Data URL：

```dart
String imageToBase64DataUrl(Uint8List imageBytes, String fileName) {
  final base64String = base64Encode(imageBytes);
  final mimeType = getMimeType(fileName); // 如: image/jpeg
  return 'data:$mimeType;base64,$base64String';
}
```

### 3. 支持的图片格式
- ✅ JPG / JPEG
- ✅ PNG
- ✅ GIF
- ✅ WebP

### 4. 图片限制
- **最大文件大小**: 5MB
- **压缩后尺寸**: 最大1920x1080
- **压缩质量**: 85%

## 🔧 修改的文件

### 1. `client/lib/widgets/enhanced_rich_text_editor.dart`
**主要改进**:
- ✅ 添加图片压缩功能 `_compressImage()`
- ✅ 添加Base64转换 `_imageToBase64DataUrl()`
- ✅ 添加MIME类型识别 `_getMimeType()`
- ✅ 改进上传逻辑 `_uploadAndInsertImage()`
  - 先尝试上传到Manifest服务器
  - 失败时自动使用Base64方案
- ✅ 支持更多图片格式（新增GIF、WebP）
- ✅ 更详细的用户提示

### 2. `client/lib/services/manifest_service.dart`
**主要改进**:
- ✅ 按照Manifest官方文档规范实现上传API
- ✅ 正确的API路径: `/api/upload/image`
- ✅ 正确的表单字段名: `image`, `entity`, `property`
- ✅ 添加详细的调试日志
- ✅ 正确解析返回的图片URL（medium/thumbnail）

### 3. `client/pubspec.yaml`
**新增依赖**:
```yaml
flutter_image_compress: ^2.1.0
```

## 📊 数据库配置

在 `server/manifest.yml` 中已配置：

```yaml
taskHistories:
  properties:
    - { name: commentImages, type: image }
```

这允许Manifest自动：
- 接收图片上传
- 生成多个尺寸（medium: 160x160, thumbnail: 80x80）
- 优化图片质量
- 返回图片URL

## 🎨 用户体验

### 上传成功流程
1. 点击上传按钮
2. 提示: "正在处理图片..."
3. 提示: "正在上传图片到服务器..."
4. 提示: "图片上传成功"
5. 图片显示在编辑器中

### 服务器失败备用流程
1. 点击上传按钮
2. 提示: "正在处理图片..."
3. 提示: "正在上传图片到服务器..."
4. （上传失败，自动切换）
5. 提示: "使用本地Base64编码存储图片"
6. 图片显示在编辑器中（使用Base64）

### 错误处理
- ❌ 未登录 → "请先登录后再上传图片"
- ❌ 文件过大 → "图片文件大小不能超过 5MB"
- ❌ 格式不支持 → "只支持 JPG、JPEG、PNG、GIF 和 WebP 格式的图片"
- ❌ 文件读取失败 → "无法读取图片文件"

## 💡 优势

### 1. 可靠性
- 双重方案确保图片总能成功插入
- 即使服务器故障也不影响用户体验

### 2. 性能
- 自动压缩减小文件大小
- 减少服务器存储压力
- 优化加载速度

### 3. 兼容性
- 支持多种常见图片格式
- Base64方案无需服务器配置
- 完全兼容现有的flutter_quill编辑器

## 🔍 调试

开发模式下会输出详细日志：

```dart
🔍 上传图片到Manifest: entity=task-histories, property=commentImages
✅ 图片压缩成功: 原始大小=2048000 bytes, 压缩后=512000 bytes
🔍 发送上传请求到: http://localhost:1111/api/upload/image
🔍 上传响应状态: 200
✅ 图片上传成功
✅ 返回数据: {medium: "...", thumbnail: "..."}
🔍 解析的图片URL: http://...
🔍 准备插入图片URL: http://...
🔍 图片embed已插入到富文本编辑器
```

## 🧪 测试建议

### 测试用例1: 正常上传
1. 启动Manifest后端服务
2. 登录系统
3. 选择一张小于5MB的图片
4. 验证图片成功上传并显示

### 测试用例2: Base64备用
1. 停止Manifest后端服务
2. 登录系统
3. 选择一张图片
4. 验证图片使用Base64编码并显示

### 测试用例3: 多图上传
1. 使用批量上传功能
2. 选择多张图片
3. 验证所有图片按顺序插入

### 测试用例4: 错误处理
1. 测试未登录状态
2. 测试超大文件（>5MB）
3. 测试不支持的格式
4. 验证错误提示正确显示

## 📚 参考资料

- [Manifest官方文档 - 文件上传](https://manifest.build/docs/upload)
- [flutter_quill文档](https://pub.dev/packages/flutter_quill)
- [flutter_image_compress文档](https://pub.dev/packages/flutter_image_compress)

## ✅ 完成状态

- [x] 实现图片压缩功能
- [x] 实现Manifest API上传
- [x] 实现Base64备用方案
- [x] 添加错误处理
- [x] 添加用户提示
- [x] 支持多种图片格式
- [x] 添加调试日志
- [x] 更新文档

## 🚀 后续优化建议

1. **性能优化**
   - 实现图片上传队列
   - 添加上传进度条
   - 支持上传取消

2. **功能增强**
   - 支持图片编辑（裁剪、旋转）
   - 支持粘贴图片
   - 支持拖拽上传

3. **用户体验**
   - 图片预览功能
   - 上传历史记录
   - 图片大小优化提示

