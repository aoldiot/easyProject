import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/manifest_service.dart';

/// 数据库管理工具
/// 用于添加缺失的数据库字段
class DatabaseManager extends ConsumerWidget {
  const DatabaseManager({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('数据库管理'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '数据库字段管理',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // 添加 attachments 字段按钮
            ElevatedButton.icon(
              onPressed: () => _addAttachmentsField(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('添加 attachments 字段到 defects 集合'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // 显示当前状态
            const Text(
              '说明：',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '• attachments 字段用于存储缺陷的附件文件ID列表\n'
              '• 字段类型：字符串数组\n'
              '• 必填：否\n'
              '• 默认值：空数组',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addAttachmentsField(BuildContext context, WidgetRef ref) async {
    // 显示信息对话框
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('数据库管理'),
          content: const Text('数据库字段管理功能已迁移到 Manifest API。\n\n请通过 Manifest 控制台或 API 来管理数据库结构。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('确定'),
            ),
          ],
        ),
      );
    }
  }
}
