import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../providers/auth_provider.dart';
import '../utils/color_extension.dart';
import '../utils/error_handler.dart';
import 'simple_rich_editor.dart';
import 'attachment_manager.dart';

class EditTaskDialog extends ConsumerStatefulWidget {
  final Task task;
  const EditTaskDialog({super.key, required this.task});

  @override
  ConsumerState<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends ConsumerState<EditTaskDialog> {
  final TextEditingController _titleController = TextEditingController();
  String _description = "";
  late DateTime _start;
  late DateTime _end;
  late TaskPriority _priority;
  late TaskStatus _status;
  String? _selectedAssigneeId;
  List<String> _attachments = [];

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.task.title;
    
    // 加载描述内容
    _description = widget.task.description;
    
    _start = widget.task.startTime;
    _end = widget.task.endTime;
    _priority = widget.task.priority;
    _status = widget.task.status;
    _selectedAssigneeId = widget.task.assignee;
    _attachments = List<String>.from(widget.task.attachments);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!mounted) return const SizedBox.shrink();
    
    final colorScheme = Theme.of(context).colorScheme;
    final membersAsync = ref.watch(projectMembersProvider(widget.task.projectsId));

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            // 标题栏
            _buildHeader(context, colorScheme),
            
            // 主要内容
            Expanded(
              child: Row(
                children: [
                  // 左侧主要内容区域
                  Expanded(
                    flex: 3,
                    child: _buildMainContent(context, colorScheme),
                  ),
                  
                  // 右侧属性面板
                  Container(
                    width: 300,
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
                      ),
                    ),
                    child: _buildAttributesPanel(context, colorScheme, membersAsync),
                  ),
                ],
              ),
            ),
            
            // 底部按钮
            _buildFooter(context, colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          Text(
            '编辑任务',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // 设置功能
            },
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题输入
          _buildTitleInput(),
          const SizedBox(height: 16),
          
          // 描述编辑器
          _buildDescriptionEditor(),
          const SizedBox(height: 16),
          
          // 附件管理
          AttachmentManager(
            attachments: _attachments,
            onAttachmentsChanged: (attachments) {
              setState(() {
                _attachments = attachments;
              });
            },
            bucketId: '68cd686d002a56394856',
          ),
        ],
      ),
    );
  }

  Widget _buildTitleInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '标题 *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            hintText: '输入标题',
            border: OutlineInputBorder(),
            counterText: '',
          ),
          maxLength: 256,
          onChanged: (value) {
            setState(() {});
          },
        ),
        Text(
          '${_titleController.text.length}/256',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '描述',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        SimpleRichEditor(
          initialContent: _description,
          placeholder: '输入描述',
          height: 200,
          onChanged: (content) {
            setState(() {
              _description = content;
            });
          },
        ),
      ],
    );
  }

  Widget _buildAttributesPanel(BuildContext context, ColorScheme colorScheme, AsyncValue membersAsync) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '属性',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          
          // 使用 Expanded 和 SingleChildScrollView 来避免溢出
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 项目
                  _buildProjectField(),
                  const SizedBox(height: 16),
                  
                  // 父任务
                  _buildParentField(),
                  const SizedBox(height: 16),
                  
                  // 负责人
                  _buildAssigneeField(membersAsync),
                  const SizedBox(height: 16),
                  
                  // 开始时间
                  _buildStartTimeField(),
                  const SizedBox(height: 16),
                  
                  // 结束时间
                  _buildEndTimeField(),
                  const SizedBox(height: 16),
                  
                  // 优先级
                  _buildPriorityField(),
                  const SizedBox(height: 16),
                  
                  // 状态
                  _buildStatusField(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '项目 *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: widget.task.projectsId,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem<String>(
              value: widget.task.projectsId,
              child: const Text('敏捷示例项目'),
            ),
          ],
          onChanged: (value) {},
        ),
      ],
    );
  }

  Widget _buildParentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '父任务',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(4),
            color: widget.task.parentTaskId != null ? Colors.grey.withOpacity(0.1) : null,
          ),
          child: Row(
            children: [
              Icon(
                Icons.task_alt,
                size: 16,
                color: widget.task.parentTaskId != null ? Colors.blue : Colors.grey,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.task.parentTaskId != null ? '当前任务是子任务' : '无父任务（顶级任务）',
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.task.parentTaskId != null ? Colors.blue : Colors.grey[600],
                    fontWeight: widget.task.parentTaskId != null ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.task.parentTaskId != null) ...[
          const SizedBox(height: 8),
          Text(
            '此任务是父任务的子任务',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAssigneeField(AsyncValue membersAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '负责人',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedAssigneeId,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: '选择负责人',
            prefixIcon: Icon(Icons.person),
          ),
          items: membersAsync.when(
            data: (members) => [
              // 添加"未分配"选项
              const DropdownMenuItem<String>(
                value: '',
                child: Row(
                  children: [
                    Icon(Icons.person_off, size: 16, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('未分配'),
                  ],
                ),
              ),
              // 添加项目成员选项，使用用户 ID 作为 value
              ...members.map<DropdownMenuItem<String>>((member) {
                return DropdownMenuItem<String>(
                  value: member.id,  // 使用用户 ID 而不是用户名
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: member.isLead ? Colors.orange : Colors.blue,
                        child: Text(
                          member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                          style: const TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              member.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (member.isLead)
                              Text(
                                '项目负责人',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
            loading: () => <DropdownMenuItem<String>>[],
            error: (_, __) => <DropdownMenuItem<String>>[],
          ),
          onChanged: (value) {
            setState(() {
              _selectedAssigneeId = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildStartTimeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '开始时间',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _start,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              setState(() {
                _start = date;
              });
            }
          },
          child: InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '选择开始时间',
              suffixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(
              '${_start.year}-${_start.month.toString().padLeft(2, '0')}-${_start.day.toString().padLeft(2, '0')}',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEndTimeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '结束时间',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _end,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              setState(() {
                _end = date;
              });
            }
          },
          child: InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '选择结束时间',
              suffixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(
              '${_end.year}-${_end.month.toString().padLeft(2, '0')}-${_end.day.toString().padLeft(2, '0')}',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '优先级',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<TaskPriority>(
          value: _priority,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: '选择优先级',
          ),
          items: TaskPriority.values.map<DropdownMenuItem<TaskPriority>>((priority) {
            return DropdownMenuItem<TaskPriority>(
              value: priority,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: priority.colorHex.toColor(),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(priority.displayName),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _priority = value;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildStatusField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '状态',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<TaskStatus>(
          value: _status,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: '选择状态',
          ),
          items: TaskStatus.values.map<DropdownMenuItem<TaskStatus>>((status) {
            return DropdownMenuItem<TaskStatus>(
              value: status,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: status.colorHex.toColor(),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(status.displayName),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _status = value;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _canSubmit() ? _submitTask : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  bool _canSubmit() {
    return _titleController.text.trim().isNotEmpty;
  }

  Future<void> _submitTask() async {
    try {
      final user = ref.read(authProvider).user;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('用户未登录')),
        );
        return;
      }

      final updatedData = {
        'projectsId': widget.task.projectsId, // 确保包含关系字段
        'title': _titleController.text.trim(),
        'assignee': _selectedAssigneeId ?? '',  // Manifest API 使用 'assignee' 而不是 'assigneeId'
        'startTime': _start.toIso8601String().split('T')[0],  // 只发送日期部分
        'endTime': _end.isBefore(_start) ? _start.toIso8601String().split('T')[0] : _end.toIso8601String().split('T')[0],
        'priority': _mapPriorityToServer(_priority),
        'status': _mapStatusToServer(_status),
        'description': _description,
        'attachments': _attachments.join(','),  // 转换为逗号分隔的字符串
      };

      await ref.read(taskListProvider.notifier).updateTask(
        taskId: widget.task.id,
        data: updatedData,
        projectId: widget.task.projectsId,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('任务已更新'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, e);
      }
    }
  }
}

// Mapping helpers (same as in task.dart)
String _mapStatusToServer(TaskStatus status) {
  switch (status) {
    case TaskStatus.todo:
      return 'todo';
    case TaskStatus.inProgress:
      return 'inProgress';
    case TaskStatus.completed:
      return 'done';
    case TaskStatus.blocked:
      return 'blocked';
    case TaskStatus.cancelled:
      return 'cancelled';
    case TaskStatus.closed:
      return 'closed';
  }
}

String _mapPriorityToServer(TaskPriority priority) {
  switch (priority) {
    case TaskPriority.low:
      return 'low';
    case TaskPriority.medium:
      return 'medium';
    case TaskPriority.high:
      return 'high';
    case TaskPriority.urgent:
      return 'urgent';
  }
}
