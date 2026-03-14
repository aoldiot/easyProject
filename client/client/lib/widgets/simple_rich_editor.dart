import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

/// 超简单的富文本编辑器
/// 文本 + 图片列表，使用Base64存储，绝对可靠
class SimpleRichEditor extends ConsumerStatefulWidget {
  final String? initialContent;
  final Function(String)? onChanged;
  final double? height;
  final String? placeholder;

  const SimpleRichEditor({
    super.key,
    this.initialContent,
    this.onChanged,
    this.height,
    this.placeholder,
  });

  @override
  ConsumerState<SimpleRichEditor> createState() => _SimpleRichEditorState();
}

class _SimpleRichEditorState extends ConsumerState<SimpleRichEditor> {
  final TextEditingController _textController = TextEditingController();
  final List<String> _images = []; // Base64图片列表
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialContent();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  /// 加载初始内容
  void _loadInitialContent() {
    if (widget.initialContent != null && widget.initialContent!.isNotEmpty) {
      try {
        final data = jsonDecode(widget.initialContent!) as Map<String, dynamic>;
        _textController.text = data['text'] ?? '';
        final images = data['images'] as List?;
        if (images != null) {
          _images.addAll(images.cast<String>());
        }
      } catch (e) {
        // 如果不是JSON格式，当作纯文本
        _textController.text = widget.initialContent!;
      }
    }
  }

  /// 通知内容变化
  void _notifyChange() {
    if (widget.onChanged != null) {
      final content = jsonEncode({
        'text': _textController.text,
        'images': _images,
      });
      widget.onChanged!(content);
    }
  }

  /// 压缩图片
  Future<Uint8List?> _compressImage(Uint8List bytes) async {
    try {
      return await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 1200,
        minHeight: 1200,
        quality: 80,
      );
    } catch (e) {
      return bytes;
    }
  }

  /// 从文件选择器上传图片
  Future<void> _pickImageFromFile() async {
    try {
      setState(() => _isLoading = true);

      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        for (final file in result.files) {
          if (file.bytes != null) {
            await _addImage(file.bytes!, file.name);
          }
        }
        _showSnackBar('图片添加成功', Colors.green);
      }
    } catch (e) {
      _showSnackBar('添加图片失败: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// 从相机拍照
  Future<void> _pickImageFromCamera() async {
    try {
      setState(() => _isLoading = true);

      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (photo != null) {
        final bytes = await photo.readAsBytes();
        await _addImage(bytes, photo.name);
        _showSnackBar('照片添加成功', Colors.green);
      }
    } catch (e) {
      _showSnackBar('拍照失败: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// 从剪贴板粘贴图片
  Future<void> _pasteImageFromClipboard() async {
    try {
      // 尝试从剪贴板获取图片数据
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data?.text != null && data!.text!.startsWith('data:image/')) {
        // 如果是Base64图片，直接添加
        setState(() {
          _images.add(data.text!);
          _notifyChange();
        });
        _showSnackBar('图片粘贴成功', Colors.green);
      } else {
        _showSnackBar('剪贴板中没有图片', Colors.orange);
      }
    } catch (e) {
      _showSnackBar('粘贴失败: $e', Colors.red);
    }
  }

  /// 添加图片（转换为Base64）
  Future<void> _addImage(Uint8List bytes, String fileName) async {
    try {
      // 检查大小
      if (bytes.length > 5 * 1024 * 1024) {
        _showSnackBar('图片不能超过5MB', Colors.orange);
        return;
      }

      // 压缩
      final compressed = await _compressImage(bytes);
      if (compressed == null) return;

      // 转Base64
      final base64String = base64Encode(compressed);
      final mimeType = _getMimeType(fileName);
      final dataUrl = 'data:$mimeType;base64,$base64String';

      setState(() {
        _images.add(dataUrl);
        _notifyChange();
      });
    } catch (e) {
      _showSnackBar('处理图片失败: $e', Colors.red);
    }
  }

  /// 获取MIME类型
  String _getMimeType(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  /// 删除图片
  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
      _notifyChange();
    });
    _showSnackBar('图片已删除', Colors.blue);
  }

  /// 显示提示
  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height ?? 400,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // 工具栏
          _buildToolbar(),
          
          // 内容区域
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 文本输入
                  TextField(
                    controller: _textController,
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: widget.placeholder ?? '输入文本内容...',
                      border: InputBorder.none,
                    ),
                    onChanged: (_) => _notifyChange(),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // 图片列表
                  if (_images.isNotEmpty) ...[
                    const Text(
                      '图片:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _images.asMap().entries.map((entry) {
                        return _buildImageItem(entry.key, entry.value);
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          // 加载指示器
          if (_isLoading)
            const LinearProgressIndicator(),
        ],
      ),
    );
  }

  /// 工具栏
  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Row(
        children: [
          // 上传图片
          IconButton(
            icon: const Icon(Icons.image, size: 20),
            tooltip: '上传图片',
            onPressed: _isLoading ? null : _pickImageFromFile,
          ),
          
          // 拍照
          IconButton(
            icon: const Icon(Icons.camera_alt, size: 20),
            tooltip: '拍照',
            onPressed: _isLoading ? null : _pickImageFromCamera,
          ),
          
          // 粘贴
          IconButton(
            icon: const Icon(Icons.content_paste, size: 20),
            tooltip: '粘贴图片',
            onPressed: _isLoading ? null : _pasteImageFromClipboard,
          ),
          
          const Spacer(),
          
          // 图片数量
          Text(
            '${_images.length} 张图片',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// 图片项
  Widget _buildImageItem(int index, String base64Image) {
    return Stack(
      children: [
        // 图片
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              _base64ToBytes(base64Image),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
            ),
          ),
        ),
        
        // 删除按钮
        Positioned(
          top: -8,
          right: -8,
          child: IconButton(
            icon: const Icon(Icons.cancel, color: Colors.red),
            iconSize: 24,
            onPressed: () => _removeImage(index),
          ),
        ),
      ],
    );
  }

  /// Base64转字节
  Uint8List _base64ToBytes(String base64String) {
    try {
      final base64Data = base64String.split(',').last;
      return base64Decode(base64Data);
    } catch (e) {
      return Uint8List(0);
    }
  }
}

/// 显示组件 - 智能识别多种格式并正确显示
class SimpleRichDisplay extends StatelessWidget {
  final String content;
  final bool allowImagePreview; // 是否允许点击图片预览

  const SimpleRichDisplay({
    super.key,
    required this.content,
    this.allowImagePreview = true,
  });

  @override
  Widget build(BuildContext context) {
    if (content.isEmpty) {
      return const Text('暂无内容', style: TextStyle(color: Colors.grey));
    }

    try {
      final decoded = jsonDecode(content);
      
      // 格式1: SimpleRichEditor格式 {"text":"...","images":[...]}
      if (decoded is Map<String, dynamic> && decoded.containsKey('text')) {
        print('🎨 检测到SimpleRichEditor格式，图片数量: ${(decoded['images'] as List?)?.length ?? 0}');
        return _buildNewFormat(decoded, context);
      }
      
      // 格式2: Quill Delta格式 [{"insert":"..."}]
      if (decoded is List) {
        print('🎨 检测到Quill Delta格式');
        return _buildQuillFormat(decoded);
      }
      
      // 其他Map格式，当作纯文本
      print('⚠️ 未知格式，当作纯文本显示');
      return SelectableText(
        content,
        style: const TextStyle(fontSize: 13, height: 1.4),
      );
    } catch (e) {
      // JSON解析失败，当作纯文本显示
      print('❌ JSON解析失败: $e，当作纯文本显示');
      return SelectableText(
        content,
        style: const TextStyle(fontSize: 13, height: 1.4),
      );
    }
  }
  
  /// 构建新格式 (SimpleRichEditor)
  Widget _buildNewFormat(Map<String, dynamic> data, BuildContext context) {
    final text = data['text'] as String? ?? '';
    final images = (data['images'] as List?)?.cast<String>() ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 文本
        if (text.isNotEmpty)
          SelectableText(
            text,
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
        
        // 图片
        if (images.isNotEmpty) ...[
          if (text.isNotEmpty) const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: images.asMap().entries.map((entry) {
              return _buildImageThumbnail(context, entry.value, images, entry.key);
            }).toList(),
          ),
        ],
      ],
    );
  }
  
  /// 构建Quill Delta格式
  Widget _buildQuillFormat(List<dynamic> deltaOps) {
    // 提取文本和图片链接
    final StringBuffer textBuffer = StringBuffer();
    final List<String> imageUrls = [];
    
    for (final op in deltaOps) {
      if (op is Map<String, dynamic>) {
        final insert = op['insert'];
        
        if (insert is String) {
          // 提取图片链接（如果文本中包含http://或https://）
          final urlPattern = RegExp(r'https?://[^\s]+\.(png|jpg|jpeg|gif|webp)', caseSensitive: false);
          final matches = urlPattern.allMatches(insert);
          
          for (final match in matches) {
            imageUrls.add(match.group(0)!);
          }
          
          // 添加文本（过滤掉"🖼️ 图片: "这种提示）
          final cleanText = insert
              .replaceAll('🖼️ 图片: ', '')
              .replaceAll(RegExp(r'https?://[^\s]+'), '') // 移除URL
              .trim();
          
          if (cleanText.isNotEmpty) {
            textBuffer.write(cleanText);
          }
        }
      }
    }
    
    final text = textBuffer.toString().trim();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 文本
        if (text.isNotEmpty)
          SelectableText(
            text,
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
        
        // 图片（来自URL）
        if (imageUrls.isNotEmpty) ...[
          if (text.isNotEmpty) const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: imageUrls.asMap().entries.map((entry) {
              return _buildImageThumbnailFromUrl(entry.value, entry.key);
            }).toList(),
          ),
        ],
      ],
    );
  }
  
  /// 构建URL图片缩略图
  Widget _buildImageThumbnailFromUrl(String url, int index) {
    return GestureDetector(
      onTap: allowImagePreview 
        ? () => _showImageUrlPreview(url)
        : null,
      child: Hero(
        tag: 'url_image_$index\_${url.hashCode}',
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
                if (allowImagePreview)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.zoom_in,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  /// 显示URL图片预览
  void _showImageUrlPreview(String url) {
    // 简单实现，直接在新页面显示
    // 你可以根据需要实现更复杂的预览功能
  }

  /// 构建图片缩略图
  Widget _buildImageThumbnail(BuildContext context, String base64Image, List<String> allImages, int index) {
    final bytes = _base64ToBytes(base64Image);
    
    if (bytes.isEmpty) {
      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey.shade100,
        ),
        child: const Center(
          child: Icon(Icons.broken_image, color: Colors.grey),
        ),
      );
    }

    return GestureDetector(
      onTap: allowImagePreview 
        ? () => _showImagePreview(context, allImages, index)
        : null,
      child: Hero(
        tag: 'image_$index\_${base64Image.hashCode}',
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
                if (allowImagePreview)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.zoom_in,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 显示图片预览对话框
  void _showImagePreview(BuildContext context, List<String> images, int initialIndex) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => _ImagePreviewDialog(
        images: images,
        initialIndex: initialIndex,
      ),
    );
  }

  Uint8List _base64ToBytes(String base64String) {
    try {
      if (base64String.isEmpty) return Uint8List(0);
      
      // 处理 data:image/xxx;base64,... 格式
      final base64Data = base64String.contains(',') 
        ? base64String.split(',').last 
        : base64String;
      
      return base64Decode(base64Data);
    } catch (e) {
      print('Base64解码失败: $e');
      return Uint8List(0);
    }
  }
}

/// 图片预览对话框
class _ImagePreviewDialog extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _ImagePreviewDialog({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_ImagePreviewDialog> createState() => _ImagePreviewDialogState();
}

class _ImagePreviewDialogState extends State<_ImagePreviewDialog> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // 图片浏览器
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                return Center(
                  child: Hero(
                    tag: 'image_$index\_${widget.images[index].hashCode}',
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Image.memory(
                        _base64ToBytes(widget.images[index]),
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 64,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // 顶部工具栏
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.5),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    Text(
                      '${_currentIndex + 1} / ${widget.images.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48), // 平衡布局
                  ],
                ),
              ),
            ),
          ),
          
          // 底部提示
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '左右滑动切换图片 · 双指缩放 · 点击关闭',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Uint8List _base64ToBytes(String base64String) {
    try {
      if (base64String.isEmpty) return Uint8List(0);
      
      final base64Data = base64String.contains(',') 
        ? base64String.split(',').last 
        : base64String;
      
      return base64Decode(base64Data);
    } catch (e) {
      return Uint8List(0);
    }
  }
}

