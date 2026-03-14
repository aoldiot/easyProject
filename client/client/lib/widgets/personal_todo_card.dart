import 'package:flutter/material.dart';
import '../providers/personal_todo_provider.dart';

class PersonalTodoCard extends StatelessWidget {
  final PersonalTodoItem todo;
  final VoidCallback? onTap;
  final Function(TodoStatus)? onStatusChange;

  const PersonalTodoCard({
    super.key,
    required this.todo,
    this.onTap,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题行
              Row(
                children: [
                  // 类型标签
                  _buildTypeTag(),
                  const SizedBox(width: 8),
                  
                  // 优先级标签
                  _buildPriorityTag(),
                  const SizedBox(width: 8),
                  
                  // 状态标签
                  _buildStatusTag(),
                  const Spacer(),
                  
                  // 进度条（如果有进度）
                  if (todo.progress > 0)
                    _buildProgressIndicator(),
                ],
              ),
              const SizedBox(height: 12),
              
              // 标题
              Text(
                todo.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              
              // 描述
              if (todo.description.isNotEmpty)
                Text(
                  todo.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 12),
              
              // 底部信息
              Row(
                children: [
                  // 创建时间
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: colorScheme.onSurface.withOpacity(0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(todo.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // 截止时间（如果有）
                  if (todo.dueDate != null) ...[
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: _getDueDateColor(),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '截止: ${_formatDate(todo.dueDate!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: _getDueDateColor(),
                        fontWeight: _isOverdue() ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                  
                  const Spacer(),
                  
                  // 状态更新按钮
                  if (onStatusChange != null)
                    _buildStatusUpdateButton(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Color(int.parse(todo.type.colorHex.replaceFirst('#', '0xFF'))),
        borderRadius: BorderRadius.circular(12),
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

  Widget _buildPriorityTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Color(int.parse(todo.priority.colorHex.replaceFirst('#', '0xFF'))),
        borderRadius: BorderRadius.circular(12),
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

  Widget _buildStatusTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Color(int.parse(todo.status.colorHex.replaceFirst('#', '0xFF'))),
        borderRadius: BorderRadius.circular(12),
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

  Widget _buildProgressIndicator() {
    return Container(
      width: 60,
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
    );
  }

  Widget _buildStatusUpdateButton() {
    return PopupMenuButton<TodoStatus>(
      icon: const Icon(Icons.more_vert, size: 16),
      tooltip: '更新状态',
      onSelected: (status) {
        if (onStatusChange != null) {
          onStatusChange!(status);
        }
      },
      itemBuilder: (context) => TodoStatus.values.map((status) {
        return PopupMenuItem<TodoStatus>(
          value: status,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Color(int.parse(status.colorHex.replaceFirst('#', '0xFF'))),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(status.displayName),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return '今天';
    } else if (difference.inDays == 1) {
      return '昨天';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}天前';
    } else {
      return '${date.month}/${date.day}';
    }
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
}
