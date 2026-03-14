import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';
import '../services/manifest_service.dart';

/// 附件显示组件
/// 用于显示和下载附件
class AttachmentDisplayWidget extends ConsumerWidget {
  final List<String> attachments;
  final String bucketId;

  const AttachmentDisplayWidget({
    super.key,
    required this.attachments,
    required this.bucketId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (attachments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '附件',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...attachments.map((fileId) => _buildAttachmentItem(context, ref, fileId)),
      ],
    );
  }

  Widget _buildAttachmentItem(BuildContext context, WidgetRef ref, String fileId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.withOpacity(0.05),
      ),
      child: Row(
        children: [
          Icon(
            _getFileIcon(fileId),
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getFileName(fileId),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '文件ID: $fileId',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.download, size: 18),
            onPressed: () => _downloadFile(context, ref, fileId),
            tooltip: '下载文件',
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFileIcon(String fileId) {
    final extension = _getFileExtension(fileId).toLowerCase();
    
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
        return Icons.image;
      case 'mp4':
      case 'avi':
      case 'mov':
        return Icons.video_file;
      case 'mp3':
      case 'wav':
      case 'flac':
        return Icons.audio_file;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.archive;
      case 'txt':
        return Icons.text_snippet;
      default:
        return Icons.attach_file;
    }
  }

  String _getFileExtension(String fileId) {
    final parts = fileId.split('.');
    return parts.length > 1 ? parts.last : '';
  }

  String _getFileName(String fileId) {
    // 尝试从文件ID中提取原始文件名
    // 文件ID格式通常是: att_timestamp_random_originalname.ext
    final parts = fileId.split('_');
    if (parts.length > 3) {
      // 取最后一部分作为文件名
      return parts.last;
    }
    return fileId;
  }

  Future<void> _downloadFile(BuildContext context, WidgetRef ref, String fileId) async {
    try {
      // 显示加载指示器
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      final manifestService = ref.read(manifestServiceProvider);
      
      // 暂时使用文件ID作为下载URL，后续可以通过 Manifest API 获取真实下载链接
      final downloadUrl = 'https://manifest-api.com/files/$fileId';

      // 关闭加载指示器
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // 直接使用 URL 下载文件
      if (context.mounted) {
        await _downloadFileFromUrl(context, downloadUrl, fileId);
      }
    } catch (e) {
      // 关闭加载指示器
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('下载失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _downloadFileFromUrl(BuildContext context, String downloadUrl, String fileId) async {
    try {
      final fileName = _getFileName(fileId);
      
      // 添加调试信息
      print('下载 URL: $downloadUrl');
      print('文件名: $fileName');
      
      if (kIsWeb) {
        // Web 平台直接打开下载链接
        final uri = Uri.parse(downloadUrl);
        print('解析的 URI: $uri');
        
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('文件 $fileName 已开始下载'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        } else {
          print('无法启动 URL: $uri');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('无法打开下载链接: $uri'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        // 移动端和桌面端使用 url_launcher 下载
        final uri = Uri.parse(downloadUrl);
        print('解析的 URI: $uri');
        
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('文件 $fileName 已开始下载'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        } else {
          print('无法启动 URL: $uri');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('无法打开下载链接: $uri'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      print('下载错误: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('下载失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
