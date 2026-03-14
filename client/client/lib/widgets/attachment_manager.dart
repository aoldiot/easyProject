import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:math';
import '../services/manifest_service.dart';
import '../providers/auth_provider.dart';

class AttachmentManager extends ConsumerStatefulWidget {
  final List<String> attachments;
  final Function(List<String>) onAttachmentsChanged;
  final String bucketId;

  const AttachmentManager({
    super.key,
    required this.attachments,
    required this.onAttachmentsChanged,
    required this.bucketId,
  });

  @override
  ConsumerState<AttachmentManager> createState() => _AttachmentManagerState();
}

class _AttachmentManagerState extends ConsumerState<AttachmentManager> {
  bool _isUploading = false;

  /// 生成符合Appwrite要求的文件ID
  /// 要求：最多36个字符，只能包含a-z, A-Z, 0-9, ., -, _，不能以特殊字符开头
  String _generateFileId(String originalName) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final random = Random().nextInt(9999).toString().padLeft(4, '0');
    
    // 清理文件名，只保留允许的字符
    final cleanName = originalName
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')
        .toLowerCase();
    
    // 确保不以特殊字符开头
    final safeName = cleanName.startsWith(RegExp(r'[^a-zA-Z0-9]')) 
        ? 'file_$cleanName' 
        : cleanName;
    
    // 组合ID，确保不超过36个字符
    final baseId = 'att_${timestamp}_$random';
    final maxNameLength = 36 - baseId.length - 1; // -1 for underscore
    
    if (safeName.length > maxNameLength) {
      return '${baseId}_${safeName.substring(0, maxNameLength)}';
    } else {
      return '${baseId}_$safeName';
    }
  }

  Future<void> _pickAndUploadFile() async {
    try {
      setState(() {
        _isUploading = true;
      });

      // 检查用户是否已登录
      final authState = ref.read(authProvider);
      if (!authState.isLoggedIn) {
        _showErrorSnackBar('请先登录后再上传文件');
        return;
      }

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );

      if (result != null && result.files.isNotEmpty) {
        // 显示文件上传信息
        _showInfoSnackBar('文件上传功能已迁移到 Manifest API。\n\n请通过 Manifest 控制台或 API 来管理文件上传。');
        
        // 模拟文件上传（仅用于演示）
        final List<String> uploadedFileIds = [];

        for (final file in result.files) {
          final fileId = _generateFileId(file.name);
          uploadedFileIds.add(fileId);
        }

        if (uploadedFileIds.isNotEmpty) {
          widget.onAttachmentsChanged([...widget.attachments, ...uploadedFileIds]);
        }
      }
    } catch (e) {
      _showErrorSnackBar('选择文件失败: $e');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<void> _removeAttachment(String fileId) async {
    try {
      // 显示删除信息
      _showInfoSnackBar('文件删除功能已迁移到 Manifest API。\n\n请通过 Manifest 控制台或 API 来管理文件删除。');

      // 从列表中移除
      final updatedAttachments = List<String>.from(widget.attachments);
      updatedAttachments.remove(fileId);
      widget.onAttachmentsChanged(updatedAttachments);
    } catch (e) {
      _showErrorSnackBar('删除文件失败: $e');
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题和添加按钮
        Row(
          children: [
            const Text(
              '附件',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: _isUploading ? null : _pickAndUploadFile,
              icon: _isUploading 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add, size: 16),
              label: Text(_isUploading ? '上传中...' : '添加附件'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        
        // 附件列表
        if (widget.attachments.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '暂无附件',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          )
        else
          ...widget.attachments.map((fileId) => _buildAttachmentItem(fileId)),
      ],
    );
  }

  Widget _buildAttachmentItem(String fileId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.shade50,
      ),
      child: Row(
        children: [
          const Icon(Icons.attach_file, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              fileId,
              style: const TextStyle(fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 18),
            onPressed: () => _removeAttachment(fileId),
            tooltip: '删除附件',
          ),
        ],
      ),
    );
  }
}
