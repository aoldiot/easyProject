import 'package:flutter/material.dart';

class RichTextEditorWidget extends StatefulWidget {
  final String? initialContent;
  final String hintText;
  final double? height;
  final bool readOnly;
  final ValueChanged<String>? onChanged;

  const RichTextEditorWidget({
    super.key,
    this.initialContent,
    this.hintText = '请输入内容...',
    this.height,
    this.readOnly = false,
    this.onChanged,
  });

  @override
  State<RichTextEditorWidget> createState() => _RichTextEditorWidgetState();
}

class _RichTextEditorWidgetState extends State<RichTextEditorWidget> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent ?? '');
    
    // 监听内容变化
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (widget.onChanged != null) {
      widget.onChanged!(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: widget.height ?? 200,
      decoration: BoxDecoration(
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: _controller,
        readOnly: widget.readOnly,
        maxLines: null,
        expands: true,
        decoration: InputDecoration(
          hintText: widget.hintText,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(12),
        ),
        textAlignVertical: TextAlignVertical.top,
      ),
    );
  }

  // 获取当前内容
  String get content => _controller.text;

  // 设置内容
  void setContent(String content) {
    _controller.text = content;
  }
}