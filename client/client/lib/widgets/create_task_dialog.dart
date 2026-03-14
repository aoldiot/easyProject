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

class CreateTaskDialog extends ConsumerStatefulWidget {
  final String projectId;
  final String? parentTaskId; // 父任务ID，如果为null则创建顶级任务
  const CreateTaskDialog({
    super.key, 
    required this.projectId,
    this.parentTaskId,
  });

  @override
  ConsumerState<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends ConsumerState<CreateTaskDialog> {
  final TextEditingController _titleController = TextEditingController();
  String _description = "";
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(days: 7));
  TaskPriority _priority = TaskPriority.medium;
  TaskStatus _status = TaskStatus.todo;
  String? _selectedAssigneeId;
  List<String> _attachments = [];
  bool _continueCreating = false;

  @override
  void initState() {
    super.initState();
    
    // 初始化负责人为当前登录用户
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider).user;
      if (user != null && _selectedAssigneeId == null) {
        setState(() {
          _selectedAssigneeId = user['id'];
        });
      }
    });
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
    final membersAsync = ref.watch(projectMembersProvider(widget.projectId));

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
            widget.parentTaskId != null ? '新建子任务' : '新建任务',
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
          value: widget.projectId,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem<String>(
              value: widget.projectId,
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
            color: widget.parentTaskId != null ? Colors.grey.withOpacity(0.1) : null,
          ),
          child: Row(
            children: [
              Icon(
                Icons.task_alt,
                size: 16,
                color: widget.parentTaskId != null ? Colors.blue : Colors.grey,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.parentTaskId != null ? '当前任务将作为子任务' : '无父任务（顶级任务）',
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.parentTaskId != null ? Colors.blue : Colors.grey[600],
                    fontWeight: widget.parentTaskId != null ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.parentTaskId != null) ...[
          const SizedBox(height: 8),
          Text(
            '此任务将作为父任务的子任务',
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
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: '选择负责人',
            prefixIcon: const Icon(Icons.person),
            // 添加必填标记
            label: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('负责人'),
                Text(' *', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return '请选择负责人';
            }
            return null;
          },
          items: membersAsync.when(
            data: (members) => [
              // 移除"未分配"选项，因为负责人是必填的
              // 直接显示项目成员选项，使用用户 ID 作为 value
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
          Checkbox(
            value: _continueCreating,
            onChanged: (value) {
              setState(() {
                _continueCreating = value ?? false;
              });
            },
          ),
          const Text('继续新建下一条'),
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
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  bool _canSubmit() {
    return _titleController.text.trim().isNotEmpty && 
           _selectedAssigneeId != null && 
           _selectedAssigneeId!.isNotEmpty;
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

      // 简单生成一个任务编号
      final String taskNumber = 'T-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

      // 验证必填字段
      if (_selectedAssigneeId == null || _selectedAssigneeId!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请选择负责人')),
        );
        return;
      }

      final task = Task(
        id: '', // 将由服务器生成
        projectsId: widget.projectId,
        title: _titleController.text.trim(),
        assignee: _selectedAssigneeId!,
        startTime: _start,
        endTime: _end.isBefore(_start) ? _start : _end,
        priority: _priority,
        status: _status,
        description: _description,
        parentTaskId: widget.parentTaskId, // 使用传入的父任务ID
        attachments: _attachments,
      );

      await ref.read(taskListProvider.notifier).createTask(
        task: task,
        tenantId: user['id'],
        taskNumber: taskNumber,
      );

      if (!_continueCreating) {
        Navigator.of(context).pop();
      } else {
        // 重置表单
        _titleController.clear();
        setState(() {
          _description = '';
          _attachments.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, e);
      }
    }
  }
}