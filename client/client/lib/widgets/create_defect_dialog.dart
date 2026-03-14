import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/defect_provider.dart';
import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import '../models/task.dart';
import '../utils/color_extension.dart';
import 'simple_rich_editor.dart';
import 'attachment_manager.dart';

class CreateDefectDialog extends ConsumerStatefulWidget {
  final String projectId;
  final String? parentDefectId; // 父缺陷ID，如果为null则创建顶级缺陷
  const CreateDefectDialog({
    super.key, 
    required this.projectId,
    this.parentDefectId,
  });

  @override
  ConsumerState<CreateDefectDialog> createState() => _CreateDefectDialogState();
}

class _CreateDefectDialogState extends ConsumerState<CreateDefectDialog> {
  final TextEditingController _titleController = TextEditingController();
  String _description = "";
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(days: 7));
  TaskPriority _priority = TaskPriority.medium;
  final TaskStatus _status = TaskStatus.todo;
  TaskType _type = TaskType.bug;
  String? _selectedAssigneeId;
  String? _selectedParentDefectId;
  List<String> _attachments = [];
  bool _continueCreating = false;

  @override
  void initState() {
    super.initState();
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
            '新建工作项',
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
                  
                  // 严重程度
                  _buildSeverityField(),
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

  Widget _buildSeverityField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '严重程度',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: '选择严重程度',
          ),
          items: const <DropdownMenuItem<String>>[
            DropdownMenuItem<String>(value: 'low', child: Text('低')),
            DropdownMenuItem<String>(value: 'medium', child: Text('中')),
            DropdownMenuItem<String>(value: 'high', child: Text('高')),
            DropdownMenuItem<String>(value: 'critical', child: Text('严重')),
          ],
          onChanged: (value) {},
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
            onPressed: _canSubmit() ? _submitDefect : null,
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
    return _titleController.text.trim().isNotEmpty && _selectedAssigneeId != null;
  }

  Future<void> _submitDefect() async {
    try {
      // 获取当前用户ID
      final currentUser = ref.read(currentUserProvider);
      final userId = currentUser?['id'] as String?;
      
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('用户未登录'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final defect = Task(
        id: '', // 将由服务器生成
        projectsId: widget.projectId,
        title: _titleController.text.trim(),
        assignee: _selectedAssigneeId!,
        startTime: _start,
        endTime: _end,
        priority: _priority,
        status: _status,
        description: _description,
        parentTaskId: _selectedParentDefectId,
        taskType: _type,
        attachments: _attachments,
      );

      await ref.read(defectListProvider.notifier).createDefect(
        defect: defect,
        projectId: widget.projectId,
        creatorId: userId,
      );

      if (!_continueCreating) {
        Navigator.of(context).pop();
      } else {
        // 重置表单
        _titleController.clear();
        _description = '';
        setState(() {
          _attachments.clear();
          _selectedParentDefectId = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('创建缺陷失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}