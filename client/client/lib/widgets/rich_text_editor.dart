import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:math';
import '../providers/auth_provider.dart';

class RichTextEditor extends ConsumerStatefulWidget {
  final QuillController controller;
  final String? placeholder;
  final double? height;
  final bool readOnly;

  const RichTextEditor({
    super.key,
    required this.controller,
    this.placeholder,
    this.height,
    this.readOnly = false,
  });

  @override
  ConsumerState<RichTextEditor> createState() => _RichTextEditorState();
}

class _RichTextEditorState extends ConsumerState<RichTextEditor> {
  late QuillController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _isLoading = false;

  /// 生成符合Appwrite要求的图片文件ID
  String _generateImageFileId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final random = Random().nextInt(9999).toString().padLeft(4, '0');
    return 'img_${timestamp}_$random';
  }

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
        // 检查剪贴板内容是否为图片URL
        final text = clipboardData!.text!;
        if (text.startsWith('http') && (text.contains('.jpg') || text.contains('.jpeg') || text.contains('.png') || text.contains('.gif'))) {
          final index = _controller.selection.baseOffset;
          final length = _controller.selection.extentOffset - index;
          
          _controller.replaceText(
            index,
            length,
            text,
            null,
          );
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
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        await _uploadAndInsertImage(file);
      }
    } catch (e) {
      _showErrorSnackBar('选择图片失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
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

      // 显示文件上传信息
      _showInfoSnackBar('图片上传功能已迁移到 Manifest API。\n\n请通过 Manifest 控制台或 API 来管理文件上传。');
      
      // 模拟文件上传（仅用于演示）
      final fileId = _generateImageFileId();
      final imageUrl = 'https://manifest-api.com/images/$fileId';

      // 插入图片到编辑器
      final index = _controller.selection.baseOffset;
      final length = _controller.selection.extentOffset - index;
      
      _controller.replaceText(
        index,
        length,
        '',
        null,
      );

      // 插入图片
      _controller.document.insert(index, BlockEmbed.image(imageUrl));
      _controller.updateSelection(
        TextSelection.collapsed(offset: index + 1),
        ChangeSource.local,
      );
    } catch (e) {
      _showErrorSnackBar('上传图片失败: $e');
    }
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
      height: widget.height ?? 300,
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
              padding: const EdgeInsets.all(12),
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
            
            // 链接
            QuillToolbarLinkStyleButton(controller: _controller),
            
            // 图片按钮
            IconButton(
              icon: const Icon(Icons.image),
              onPressed: _isLoading ? null : _insertImageFromFile,
              tooltip: '插入图片',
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
          ],
        ),
      ),
    );
  }
}
