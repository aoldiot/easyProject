import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
import 'dart:convert';

/// 富文本显示组件
/// 用于正确显示 Quill 富文本内容
class RichTextDisplayWidget extends StatefulWidget {
  final String content;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? height;

  const RichTextDisplayWidget({
    super.key,
    required this.content,
    this.style,
    this.maxLines,
    this.overflow,
    this.height,
  });

  @override
  State<RichTextDisplayWidget> createState() => _RichTextDisplayWidgetState();
}

class _RichTextDisplayWidgetState extends State<RichTextDisplayWidget> {
  QuillController? _controller;
  FocusNode? _focusNode;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(RichTextDisplayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 只有当内容发生变化时才重新初始化控制器
    if (oldWidget.content != widget.content) {
      _initializeController();
    }
  }

  void _initializeController() {
    // 清理旧的控制器和焦点节点
    _controller?.dispose();
    _focusNode?.dispose();
    
    if (widget.content.isNotEmpty) {
      try {
        // 尝试解析为 Delta JSON 格式
        final List<dynamic> deltaJson = jsonDecode(widget.content);
        final document = Document.fromJson(deltaJson);
        
        // 创建新的控制器和焦点节点
        _controller = QuillController(
          document: document,
          selection: const TextSelection.collapsed(offset: 0),
        );
        _focusNode = FocusNode();
      } catch (e) {
        // 如果解析失败，尝试作为纯文本处理
        try {
          final document = Document()..insert(0, widget.content);
          _controller = QuillController(
            document: document,
            selection: const TextSelection.collapsed(offset: 0),
          );
          _focusNode = FocusNode();
        } catch (e2) {
          // 如果都失败了，清理控制器
          _controller = null;
          _focusNode = null;
        }
      }
    } else {
      _controller = null;
      _focusNode = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _focusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.content.isEmpty) {
      return Text(
        '暂无内容',
        style: widget.style?.copyWith(color: Colors.grey),
        maxLines: widget.maxLines,
        overflow: widget.overflow,
      );
    }

    // 如果有有效的控制器，使用QuillEditor显示
    if (_controller != null && _focusNode != null) {
      return SizedBox(
        height: widget.height,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: widget.height ?? 0,
              maxWidth: double.infinity,
            ),
            child: AbsorbPointer(
              child: QuillEditor.basic(
                controller: _controller!,
                focusNode: _focusNode!,
              ),
            ),
          ),
        ),
      );
    } else {
      // 如果解析失败，显示为纯文本
      return Text(
        widget.content,
        style: widget.style,
        maxLines: widget.maxLines,
        overflow: widget.overflow,
      );
    }
  }
}

/// 简化的富文本显示组件
/// 用于显示简单的富文本内容
class SimpleRichTextDisplay extends StatefulWidget {
  final String content;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const SimpleRichTextDisplay({
    super.key,
    required this.content,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  State<SimpleRichTextDisplay> createState() => _SimpleRichTextDisplayState();
}

class _SimpleRichTextDisplayState extends State<SimpleRichTextDisplay> {
  QuillController? _controller;
  FocusNode? _focusNode;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(SimpleRichTextDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 只有当内容发生变化时才重新初始化控制器
    if (oldWidget.content != widget.content) {
      _initializeController();
    }
  }

  void _initializeController() {
    // 清理旧的控制器和焦点节点
    _controller?.dispose();
    _focusNode?.dispose();
    
    if (widget.content.isNotEmpty && widget.content != '暂无描述') {
      try {
        // 尝试解析为 Delta JSON 格式
        final List<dynamic> deltaJson = jsonDecode(widget.content);
        final document = Document.fromJson(deltaJson);
        
        // 创建新的控制器和焦点节点
        _controller = QuillController(
          document: document,
          selection: const TextSelection.collapsed(offset: 0),
        );
        _focusNode = FocusNode();
      } catch (e) {
        // 解析失败，清理控制器
        _controller = null;
        _focusNode = null;
      }
    } else {
      _controller = null;
      _focusNode = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _focusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.content.isEmpty || widget.content == '暂无描述') {
      return Text(
        '暂无内容',
        style: widget.style?.copyWith(color: Colors.grey),
        maxLines: widget.maxLines,
        overflow: widget.overflow,
      );
    }

    // 如果有有效的控制器，使用QuillEditor显示
    if (_controller != null && _focusNode != null) {
      return SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: double.infinity,
          ),
          child: AbsorbPointer(
            child: QuillEditor.basic(
              controller: _controller!,
              focusNode: _focusNode!,
            ),
          ),
        ),
      );
    } else {
      // 如果解析失败或内容为空，显示为纯文本
      return Text(
        widget.content,
        style: widget.style,
        maxLines: widget.maxLines,
        overflow: widget.overflow,
      );
    }
  }
}
