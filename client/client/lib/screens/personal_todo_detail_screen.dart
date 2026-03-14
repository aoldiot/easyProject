import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/personal_todo_provider.dart';
import '../models/task.dart';
import '../models/defect.dart';

class PersonalTodoDetailScreen extends ConsumerWidget {
  final PersonalTodoItem todo;

  const PersonalTodoDetailScreen({
    super.key,
    required this.todo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('${todo.type.displayName}详情'),
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _showStatusUpdateDialog(context, ref),
            icon: const Icon(Icons.edit),
            tooltip: '更新状态',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 基本信息卡片
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 标题和状态
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            todo.title,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        _buildStatusChip(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // 类型和优先级
                    Row(
                      children: [
                        _buildTypeChip(),
                        const SizedBox(width: 8),
                        _buildPriorityChip(),
                        const Spacer(),
                        if (todo.progress > 0) _buildProgressIndicator(context),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // 描述
                    if (todo.description.isNotEmpty) ...[
                      Text(
                        '描述',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        todo.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurface.withOpacity(0.8),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    
                    // 时间信息
                    _buildTimeInfo(context),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // 详细信息卡片
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '详细信息',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(context, 'ID', todo.id),
                    _buildDetailRow(context, '项目ID', todo.projectId),
                    _buildDetailRow(context, '创建时间', _formatDateTime(todo.createdAt)),
                    if (todo.dueDate != null)
                      _buildDetailRow(context, '截止时间', _formatDateTime(todo.dueDate!)),
                    _buildDetailRow(context, '进度', '${todo.progress}%'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // 操作按钮
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showStatusUpdateDialog(context, ref),
                    icon: const Icon(Icons.edit),
                    label: const Text('更新状态'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    label: const Text('关闭'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(int.parse(todo.status.colorHex.replaceFirst('#', '0xFF'))),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        todo.status.displayName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTypeChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(int.parse(todo.type.colorHex.replaceFirst('#', '0xFF'))),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        todo.type.displayName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildPriorityChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(int.parse(todo.priority.colorHex.replaceFirst('#', '0xFF'))),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        todo.priority.displayName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '${todo.progress}%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 80,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: todo.progress / 100,
            child: Container(
              decoration: BoxDecoration(
                color: Color(int.parse(todo.status.colorHex.replaceFirst('#', '0xFF'))),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeInfo(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '时间信息',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.access_time,
              size: 16,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(width: 8),
            Text(
              '创建时间: ${_formatDateTime(todo.createdAt)}',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
        if (todo.dueDate != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 16,
                color: _getDueDateColor(),
              ),
              const SizedBox(width: 8),
              Text(
                '截止时间: ${_formatDateTime(todo.dueDate!)}',
                style: TextStyle(
                  fontSize: 14,
                  color: _getDueDateColor(),
                  fontWeight: _isOverdue() ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Color _getDueDateColor() {
    if (todo.dueDate == null) return Colors.grey;
    
    final now = DateTime.now();
    final dueDate = todo.dueDate!;
    final difference = dueDate.difference(now);
    
    if (difference.isNegative) {
      return Colors.red; // 已过期
    } else if (difference.inDays <= 1) {
      return Colors.orange; // 即将到期
    } else {
      return Colors.grey; // 正常
    }
  }

  bool _isOverdue() {
    if (todo.dueDate == null) return false;
    return DateTime.now().isAfter(todo.dueDate!);
  }

  void _showStatusUpdateDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('更新状态'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: TodoStatus.values.map((status) {
            final isCurrentStatus = status == todo.status;
            return ListTile(
              leading: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Color(int.parse(status.colorHex.replaceFirst('#', '0xFF'))),
                  shape: BoxShape.circle,
                ),
              ),
              title: Text(status.displayName),
              trailing: isCurrentStatus ? const Icon(Icons.check) : null,
              onTap: () {
                Navigator.of(context).pop();
                _updateStatus(ref, status);
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }

  void _updateStatus(WidgetRef ref, TodoStatus newStatus) {
    // TODO: 实现状态更新逻辑
    ScaffoldMessenger.of(ref.context).showSnackBar(
      SnackBar(
        content: Text('${todo.title} 状态已更新为 ${newStatus.displayName}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
