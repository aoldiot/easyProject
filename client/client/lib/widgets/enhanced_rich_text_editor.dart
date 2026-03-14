import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../services/manifest_service.dart';
import '../providers/auth_provider.dart';

class EnhancedRichTextEditor extends ConsumerStatefulWidget {
  final QuillController controller;
  final String? placeholder;
  final double? height;
  final bool readOnly;
  final Function(QuillController)? onControllerChanged;

  const EnhancedRichTextEditor({
    super.key,
    required this.controller,
    this.placeholder,
    this.height,
    this.readOnly = false,
    this.onControllerChanged,
  });

  @override
  ConsumerState<EnhancedRichTextEditor> createState() => _EnhancedRichTextEditorState();
}

class _EnhancedRichTextEditorState extends ConsumerState<EnhancedRichTextEditor> {
  late QuillController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _isLoading = false;


  @override
  void initState() {
    super.initState();
    _controller = widget.controller;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _insertImageFromClipboard() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      if (clipboardData?.text != null) {
        final text = clipboardData!.text!;
        if (text.startsWith('http') && (text.contains('.jpg') || text.contains('.jpeg') || text.contains('.png') || text.contains('.gif'))) {
          _insertImageUrl(text);
        }
      }
    } catch (e) {
      _showErrorSnackBar('从剪贴板插入图片失败: $e');
    }
  }

  Future<void> _insertImageFromFile() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true, // 允许选择多张图片
      );

      if (result != null && result.files.isNotEmpty) {
        // 显示批量上传进度
        _showInfoSnackBar('准备上传 ${result.files.length} 张图片...');
        
        // 逐个上传并插入图片
        for (int i = 0; i < result.files.length; i++) {
          final file = result.files[i];
          _showInfoSnackBar('正在上传第 ${i + 1}/${result.files.length} 张图片...');
          await _uploadAndInsertImage(file);
          
          // 在图片之间添加换行，让布局更美观
          if (i < result.files.length - 1) {
            _insertNewLine();
          }
        }
        
        _showInfoSnackBar('所有图片上传完成！');
      }
    } catch (e) {
      _showErrorSnackBar('选择图片失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 压缩图片
  Future<Uint8List?> _compressImage(Uint8List imageBytes, String fileName) async {
    try {
      final result = await FlutterImageCompress.compressWithList(
        imageBytes,
        minWidth: 1920,
        minHeight: 1080,
        quality: 85,
      );
      if (kDebugMode) {
        print('✅ 图片压缩成功: 原始=${imageBytes.length} bytes, 压缩后=${result.length} bytes');
      }
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ 图片压缩失败，使用原图: $e');
      }
      return imageBytes;
    }
  }

  /// 将图片转换为Base64 Data URL
  String _imageToBase64DataUrl(Uint8List imageBytes, String fileName) {
    final base64String = base64Encode(imageBytes);
    final mimeType = _getMimeType(fileName);
    return 'data:$mimeType;base64,$base64String';
  }

  /// 获取文件的MIME类型
  String _getMimeType(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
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

  Future<void> _uploadAndInsertImage(PlatformFile file) async {
    try {
      // 检查用户是否已登录
      final authState = ref.read(authProvider);
      if (!authState.isLoggedIn) {
        _showErrorSnackBar('请先登录后再上传图片');
        return;
      }

      // 检查文件大小 (限制为 5MB)
      if (file.size > 5 * 1024 * 1024) {
        _showErrorSnackBar('图片文件大小不能超过 5MB');
        return;
      }

      // 检查文件类型
      final fileName = file.name.toLowerCase();
      if (!fileName.endsWith('.jpg') && 
          !fileName.endsWith('.jpeg') && 
          !fileName.endsWith('.png') &&
          !fileName.endsWith('.gif') &&
          !fileName.endsWith('.webp')) {
        _showErrorSnackBar('只支持 JPG、JPEG、PNG、GIF 和 WebP 格式的图片');
        return;
      }

      if (file.bytes == null) {
        _showErrorSnackBar('无法读取图片文件');
        return;
      }

      _showInfoSnackBar('正在处理图片...');

      // 压缩图片
      final compressedBytes = await _compressImage(file.bytes!, file.name);
      if (compressedBytes == null) {
        _showErrorSnackBar('图片处理失败');
        return;
      }

      // 直接使用Base64编码（最可靠的方案）
      if (kDebugMode) {
        print('🔍 使用Base64编码存储图片');
      }
      _showInfoSnackBar('正在编码图片...');
      
      final imageUrl = _imageToBase64DataUrl(compressedBytes, file.name);
      
      if (kDebugMode) {
        print('✅ Base64编码完成，长度: ${imageUrl.length}');
      }
      
      _showInfoSnackBar('图片处理完成');
      
      // 插入图片到编辑器
      _insertImageUrl(imageUrl);

    } catch (e) {
      _showErrorSnackBar('图片处理失败: $e');
      if (kDebugMode) {
        print('❌ 图片处理异常: $e');
      }
    }
  }

  void _insertImageUrl(String imageUrl) {
    if (!mounted) return;
    
    if (kDebugMode) {
      print('🔍 准备插入图片: ${imageUrl.substring(0, 50)}...');
    }
    
    // 使用 addPostFrameCallback 确保在正确的时机插入
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      try {
        final index = _controller.selection.baseOffset;
        
        // 验证索引
        if (index < 0 || index > _controller.document.length) {
          if (kDebugMode) {
            print('⚠️ 索引无效: $index');
          }
          return;
        }
        
        // 使用setState包裹所有操作
        setState(() {
          _controller.document.insert(index, BlockEmbed.image(imageUrl));
          _controller.updateSelection(
            TextSelection.collapsed(offset: index + 1),
            ChangeSource.local,
          );
        });
        
        if (kDebugMode) {
          print('✅ 图片插入成功');
        }
        
        // 延迟通知父组件
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && widget.onControllerChanged != null) {
            widget.onControllerChanged!(_controller);
          }
        });
        
      } catch (e) {
        if (kDebugMode) {
          print('❌ 插入错误: $e');
        }
      }
    });
  }

  void _insertNewLine() {
    final index = _controller.selection.baseOffset;
    _controller.document.insert(index, '\n');
    _controller.updateSelection(
      TextSelection.collapsed(offset: index + 1),
      ChangeSource.local,
    );
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showInfoSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.blue,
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
          if (!widget.readOnly) _buildToolbar(),
          
          // 编辑器
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: QuillEditor.basic(
                controller: _controller,
                focusNode: _focusNode,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // 撤销/重做
            QuillToolbarHistoryButton(
              controller: _controller,
              isUndo: true,
            ),
            QuillToolbarHistoryButton(
              controller: _controller,
              isUndo: false,
            ),
            const SizedBox(width: 8),
            
            // 标题
            _buildHeadingButton('H1', Attribute.h1),
            _buildHeadingButton('H2', Attribute.h2),
            _buildHeadingButton('H3', Attribute.h3),
            const SizedBox(width: 8),
            
            // 文本格式
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.bold,
            ),
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.italic,
            ),
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.underline,
            ),
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.strikeThrough,
            ),
            const SizedBox(width: 8),
            
            // 文本颜色
            QuillToolbarColorButton(
              controller: _controller,
              isBackground: false,
            ),
            QuillToolbarColorButton(
              controller: _controller,
              isBackground: true,
            ),
            const SizedBox(width: 8),
            
            // 列表
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.ul,
            ),
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.ol,
            ),
            const SizedBox(width: 8),
            
            // 对齐
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.leftAlignment,
            ),
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.centerAlignment,
            ),
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.rightAlignment,
            ),
            const SizedBox(width: 8),
            
            // 链接
            QuillToolbarLinkStyleButton(controller: _controller),
            
            // 图片按钮
            QuillToolbarImageButton(
              controller: _controller,
              options: const QuillToolbarImageButtonOptions(
                iconData: Icons.image,
              ),
            ),
            
            // 自定义图片上传按钮
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: _isLoading ? null : _insertImageFromFile,
              tooltip: '上传图片（支持多选）',
            ),
            
            // 剪贴板图片按钮
            IconButton(
              icon: const Icon(Icons.content_paste),
              onPressed: _isLoading ? null : _insertImageFromClipboard,
              tooltip: '从剪贴板插入图片',
            ),
            
            const SizedBox(width: 8),
            
            // 代码块
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.codeBlock,
            ),
            
            // 引用
            QuillToolbarToggleStyleButton(
              controller: _controller,
              attribute: Attribute.blockQuote,
            ),
            
            const SizedBox(width: 8),
            
            // 清除格式
            IconButton(
              icon: const Icon(Icons.format_clear),
              onPressed: () {
                // 简单的清除格式实现
                _controller.formatSelection(Attribute.bold);
                _controller.formatSelection(Attribute.italic);
                _controller.formatSelection(Attribute.underline);
              },
              tooltip: '清除格式',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeadingButton(String text, Attribute attribute) {
    return TextButton(
      onPressed: () {
        _controller.formatSelection(attribute);
        widget.onControllerChanged?.call(_controller);
      },
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}