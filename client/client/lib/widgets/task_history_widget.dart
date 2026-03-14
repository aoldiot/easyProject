import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/task_history.dart';
import '../services/task_history_service.dart';
import '../services/manifest_service.dart';
import '../providers/auth_provider.dart';
import '../providers/task_history_provider.dart';
import '../utils/color_extension.dart';
import 'simple_rich_editor.dart';

class TaskHistoryWidget extends ConsumerStatefulWidget {
  final String taskId;

  const TaskHistoryWidget({
    super.key,
    required this.taskId,
  });

  @override
  ConsumerState<TaskHistoryWidget> createState() => TaskHistoryWidgetState();
}

class TaskHistoryWidgetState extends ConsumerState<TaskHistoryWidget> {
  @override
  void initState() {
    super.initState();
    // 加载历史记录
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(taskHistoryProvider(widget.taskId).notifier).loadForTask(widget.taskId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final historiesAsync = ref.watch(taskHistoryProvider(widget.taskId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题和刷新按钮
        Row(
          children: [
            const Text(
              '历史记录',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () {
                ref.read(taskHistoryProvider(widget.taskId).notifier).loadForTask(widget.taskId);
              },
              icon: const Icon(Icons.refresh, size: 20),
              tooltip: '刷新历史记录',
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // 历史记录内容
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: 200,
            maxHeight: 400,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _buildHistoryContent(historiesAsync),
        ),
      ],
    );
  }

  Widget _buildHistoryContent(AsyncValue<List<TaskHistory>> historiesAsync) {
    return historiesAsync.when(
      data: (histories) {
        print('🔍 历史记录数据: ${histories.length} 条');
        for (int i = 0; i < histories.length; i++) {
          print('🔍 历史记录 $i: ${histories[i].description} - ${histories[i].comment}');
        }
        
        if (histories.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history,
                    size: 48,
                    color: Colors.grey.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '暂无历史记录',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: histories.length,
          itemBuilder: (context, index) {
            final history = histories[index];
            print('🔍 渲染历史记录 $index: ${history.description}');
            return _buildHistoryItem(history);
          },
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('加载历史记录中...'),
            ],
          ),
        ),
      ),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red.withOpacity(0.6),
              ),
              const SizedBox(height: 16),
              Text(
                '加载失败',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.read(taskHistoryProvider(widget.taskId).notifier).loadForTask(widget.taskId);
                },
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryItem(TaskHistory history) {
    final colorScheme = Theme.of(context).colorScheme;
    final actionColor = history.actionColorHex.toColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: actionColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 操作信息头部
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: actionColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  history.actionDisplayName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: actionColor,
                  ),
                ),
              ),
              Text(
                _formatDateTime(history.createdAt),
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // 操作描述（评论类型不显示描述）
          if (history.description.isNotEmpty && history.action != TaskHistoryAction.addComment)
            Text(
              history.description,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
              ),
            ),
          
          // 评论内容
          if (history.hasComment)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: colorScheme.outline.withOpacity(0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.comment,
                        size: 14,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '评论',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SimpleRichDisplay(
                    content: history.comment!,
                  ),
                ],
              ),
            ),
          
          // 变更详情已移除（oldValues 和 newValues 字段已删除）
          
          // 用户信息
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.person,
                size: 12,
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
              const SizedBox(width: 4),
              Text(
                history.userName ?? '未知用户',
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    // 格式化时间部分
    final timeFormat = DateFormat('HH:mm');
    final timeStr = timeFormat.format(dateTime);
    
    if (dateOnly == today) {
      // 今天：显示"今天 HH:mm"
      return '今天 $timeStr';
    } else if (dateOnly == today.subtract(const Duration(days: 1))) {
      // 昨天：显示"昨天 HH:mm"
      return '昨天 $timeStr';
    } else if (dateTime.year == now.year) {
      // 今年：显示"MM-dd HH:mm"
      final dateFormat = DateFormat('MM-dd');
      return '${dateFormat.format(dateTime)} $timeStr';
    } else {
      // 其他年份：显示"yyyy-MM-dd HH:mm"
      final dateFormat = DateFormat('yyyy-MM-dd');
      return '${dateFormat.format(dateTime)} $timeStr';
    }
  }

  /// 刷新历史记录（供外部调用）
  void refresh() {
    ref.read(taskHistoryProvider(widget.taskId).notifier).loadForTask(widget.taskId);
  }
}
