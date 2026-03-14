import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../providers/defect_provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../utils/color_extension.dart';
import 'simple_rich_editor.dart';
import 'attachment_manager.dart';

class EditDefectDialog extends ConsumerStatefulWidget {
  final Task defect;
  
  const EditDefectDialog({
    super.key,
    required this.defect,
  });

  @override
  ConsumerState<EditDefectDialog> createState() => _EditDefectDialogState();
}

class _EditDefectDialogState extends ConsumerState<EditDefectDialog> {
  late TextEditingController _titleController;
  String _description = "";
  late DateTime _start;
  late DateTime _end;
  late TaskPriority _priority;
  late TaskStatus _status;
  late TaskType _type;
  late String? _selectedAssigneeId;
  late String? _selectedParentDefectId;
  List<String> _attachments = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.defect.title);
    
    // 加载描述内容
    _description = widget.defect.description;
    
    _start = widget.defect.startTime;
    _end = widget.defect.endTime;
    _priority = widget.defect.priority;
    _status = widget.defect.status;
    _type = widget.defect.taskType;
    _selectedAssigneeId = widget.defect.assignee.isEmpty ? null : widget.defect.assignee;
    _selectedParentDefectId = widget.defect.parentTaskId;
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
    final membersAsync = ref.watch(projectMembersProvider(widget.defect.projectsId));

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
            '编辑工作项',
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
                  
                  // 工作项类型
                  _buildTypeField(),
                  const SizedBox(height: 16),
                  
                  // 父工作项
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
          value: widget.defect.projectsId,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem<String>(
              value: widget.defect.projectsId,
              child: const Text('敏捷示例项目'),
            ),
          ],
          onChanged: (value) {},
        ),
      ],
    );
  }

  Widget _buildTypeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '工作项类型 *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<TaskType>(
          value: _type,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: TaskType.values.map<DropdownMenuItem<TaskType>>((type) {
            return DropdownMenuItem<TaskType>(
              value: type,
              child: Row(
                children: [
                  Icon(
                    Icons.bug_report,
                    size: 16,
                    color: type.colorHex.toColor(),
                  ),
                  const SizedBox(width: 8),
                  Text(type.displayName),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _type = value;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildParentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '父工作项',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: TextEditingController(text: _selectedParentDefectId ?? ''),
          decoration: const InputDecoration(
            hintText: '搜索标题或编号',
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            setState(() {
              _selectedParentDefectId = value.isNotEmpty ? value : null;
            });
          },
        ),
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
            data: (members) => members.map<DropdownMenuItem<String>>((member) {
              return DropdownMenuItem<String>(
                value: member.id,
                child: Text(member.name),
              );
            }).toList(),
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
            onPressed: _canSubmit() ? _updateDefect : null,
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

  Future<void> _updateDefect() async {
    try {
      final updateData = {
        'projects': widget.defect.projectsId, // Use relationship field for belongsTo
        'title': _titleController.text.trim(),
        'description': _description,
        'assignee': _selectedAssigneeId ?? '',
        'startTime': _start.toIso8601String().split('T')[0],
        'endTime': _end.toIso8601String().split('T')[0],
        'priority': _mapPriorityToServer(_priority),
        'status': _mapStatusToServer(_status),
        'taskType': _mapTypeToServer(_type),
        'attachments': _attachments.join(','),
      };

      await ref.read(defectListProvider.notifier).updateDefect(
        defectId: widget.defect.id,
        data: updateData,
        projectId: widget.defect.projectsId,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('缺陷更新成功')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('更新缺陷失败: $e')),
        );
      }
    }
  }

  // Mapping helpers between client enums and server enum values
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

  String _mapTypeToServer(TaskType type) {
    switch (type) {
      case TaskType.bug:
        return 'bug';
      case TaskType.task:
        return 'task';
    }
  }
}