// 富文本编辑器迁移辅助文件
// 此文件用于说明如何从旧编辑器迁移到新编辑器

/* 
========================
迁移指南
========================

旧方案 (EnhancedRichTextEditor):
----------------------------------
import 'package:flutter_quill/flutter_quill.dart';
import 'enhanced_rich_text_editor.dart';

class MyWidget extends StatefulWidget {
  ...
}

class _MyWidgetState extends State<MyWidget> {
  late QuillController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = QuillController.basic();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  // 获取内容
  void _submit() {
    final delta = _controller.document.toDelta();
    final content = jsonEncode(delta.toJson());
    // 使用content...
  }
  
  @override
  Widget build(BuildContext context) {
    return EnhancedRichTextEditor(
      controller: _controller,
      placeholder: '请输入...',
      height: 300,
      onControllerChanged: (controller) {},
    );
  }
}


新方案 (SimpleRichEditor):
----------------------------------
import 'simple_rich_editor.dart';

class MyWidget extends StatefulWidget {
  ...
}

class _MyWidgetState extends State<MyWidget> {
  String _content = '';
  
  @override
  void initState() {
    super.initState();
  }
  
  @override
  void dispose() {
    super.dispose();
  }
  
  // 获取内容
  void _submit() {
    // 直接使用_content
    // _content已经是JSON格式字符串
  }
  
  @override
  Widget build(BuildContext context) {
    return SimpleRichEditor(
      initialContent: _content,
      placeholder: '请输入...',
      height: 300,
      onChanged: (content) {
        setState(() {
          _content = content;
        });
      },
    );
  }
}


========================
需要修改的文件列表
========================

1. task_detail_dialog.dart  ✅ 已完成
2. defect_detail_dialog.dart
3. create_task_dialog.dart
4. edit_task_dialog.dart
5. assign_defect_dialog.dart
6. create_defect_dialog.dart
7. edit_defect_dialog.dart
8. rich_text_editor_dialog.dart

========================
修改步骤
========================

对于每个文件：

1. 删除导入：
   - import 'package:flutter_quill/flutter_quill.dart';
   - import 'enhanced_rich_text_editor.dart';
   
2. 添加导入：
   + import 'simple_rich_editor.dart';

3. 替换变量：
   - late QuillController _controller;
   + String _content = '';

4. 删除init/dispose:
   - _controller = QuillController.basic();
   - _controller.dispose();

5. 替换编辑器组件：
   - EnhancedRichTextEditor(controller: _controller, ...)
   + SimpleRichEditor(initialContent: _content, onChanged: (c) => setState(() => _content = c), ...)

6. 替换内容获取：
   - final delta = _controller.document.toDelta();
   - final content = jsonEncode(delta.toJson());
   + // 直接使用 _content

*/

