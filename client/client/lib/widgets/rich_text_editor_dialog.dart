import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'dart:convert';

class RichTextEditorDialog extends StatefulWidget {
  final String? initialContent;
  final String title;
  final String hintText;

  const RichTextEditorDialog({
    super.key,
    this.initialContent,
    this.title = '编辑内容',
    this.hintText = '请输入内容...',
  });

  @override
  State<RichTextEditorDialog> createState() => _RichTextEditorDialogState();
}

class _RichTextEditorDialogState extends State<RichTextEditorDialog> {
  late QuillController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    
    // 初始化QuillController
    if (widget.initialContent != null && widget.initialContent!.isNotEmpty) {
      // 如果有初始内容，使用纯文本创建文档
      final document = Document()..insert(0, widget.initialContent!);
      _controller = QuillController(
        document: document,
        selection: const TextSelection.collapsed(offset: 0),
      );
    } else {
      // 如果没有初始内容，创建空文档
      _controller = QuillController.basic();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            // 标题栏
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.edit_note,
                    color: colorScheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            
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
            
            // 底部按钮
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      final content = _controller.document.toPlainText();
                      Navigator.of(context).pop(content);
                    },
                    child: const Text('确定'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 富文本显示组件
class RichTextDisplay extends StatelessWidget {
  final String content;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const RichTextDisplay({
    super.key,
    required this.content,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    if (content.isEmpty) {
      return Text(
        '暂无内容',
        style: style?.copyWith(color: Colors.grey),
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    try {
      // 尝试解析为Delta JSON格式
      final List<dynamic> deltaJson = jsonDecode(content);
      final document = Document.fromJson(deltaJson);
      final controller = QuillController(
        document: document,
        selection: const TextSelection.collapsed(offset: 0),
      );

      return AbsorbPointer(
        child: QuillEditor(
          controller: controller,
          scrollController: ScrollController(),
          focusNode: FocusNode(),
        ),
      );
    } catch (e) {
      // 如果解析失败，尝试作为纯文本处理
      try {
        final document = Document()..insert(0, content);
        final controller = QuillController(
          document: document,
          selection: const TextSelection.collapsed(offset: 0),
        );

        return AbsorbPointer(
          child: QuillEditor(
            controller: controller,
            scrollController: ScrollController(),
            focusNode: FocusNode(),
          ),
        );
      } catch (e2) {
        // 如果都失败了，显示为纯文本
        return Text(
          content,
          style: style,
          maxLines: maxLines,
          overflow: overflow,
        );
      }
    }
  }
}