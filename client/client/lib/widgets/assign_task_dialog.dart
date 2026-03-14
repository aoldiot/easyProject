import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/manifest_service.dart';
import '../providers/task_provider.dart';
import '../providers/defect_provider.dart';
import '../providers/task_history_provider.dart';
import '../providers/auth_provider.dart';
import '../models/task.dart';
import 'simple_rich_editor.dart';

class AssignTaskDialog extends ConsumerStatefulWidget {
  final String taskId;
  final String projectId;
  final String currentAssigneeId;
  final TaskType taskType; // 区分任务和缺陷
  final bool isDefect; // 是否为缺陷

  const AssignTaskDialog({
    super.key,
    required this.taskId,
    required this.projectId,
    required this.currentAssigneeId,
    required this.taskType,
    this.isDefect = false,
  });

  @override
  ConsumerState<AssignTaskDialog> createState() => _AssignTaskDialogState();
}

class _AssignTaskDialogState extends ConsumerState<AssignTaskDialog> {
  String? _selectedMemberId;
  String _comment = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // 设置初始值为当前指派人
    _selectedMemberId = widget.currentAssigneeId;
  }

  Future<void> _assignTask() async {
    if (_selectedMemberId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择指派人员')),
      );
      return;
    }

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final manifestService = ref.read(manifestServiceProvider);
      
      // 获取项目成员信息
      final membersAsync = ref.read(projectMembersProvider(widget.projectId));
      final members = membersAsync.when(
        data: (members) => members,
        loading: () => <ProjectMember>[],
        error: (_, __) => <ProjectMember>[],
      );

      // 更新任务分配者
      final updateData = <String, dynamic>{
        'assignee': _selectedMemberId == null || _selectedMemberId!.isEmpty ? null : _selectedMemberId!,
      };
      
      await manifestService.updateTask(widget.taskId, updateData);

      // 记录指派历史
      try {
        final currentUser = ref.read(currentUserProvider);
        final userId = currentUser?['id'] as String?;
        
        await ref.read(taskHistoryProvider(widget.taskId).notifier).recordAssign(
          taskId: widget.taskId,
          oldAssignee: widget.currentAssigneeId,
          newAssignee: _selectedMemberId!,
          userId: userId,
        );
        
        // 如果有评论，单独添加评论记录
        if (_comment.trim().isNotEmpty) {
          await ref.read(taskHistoryProvider(widget.taskId).notifier).addComment(
            taskId: widget.taskId,
            comment: _comment.trim(),
            userId: userId,
          );
        }
      } catch (e) {
        debugPrint('记录指派历史失败: $e');
      }

      // 刷新数据
      if (widget.isDefect) {
        ref.read(defectListProvider.notifier).loadForProject(widget.projectId);
      } else {
        ref.read(taskListProvider.notifier).loadForProject(widget.projectId);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
        final assigneeName = (_selectedMemberId == null || _selectedMemberId!.isEmpty)
            ? '未分配' 
            : members.firstWhere(
                (member) => member.id == _selectedMemberId,
                orElse: () => ProjectMember(id: _selectedMemberId!, name: _selectedMemberId!),
              ).name;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已指派给 $assigneeName')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('指派失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildAssigneeField() {
    final membersAsync = ref.watch(projectMembersProvider(widget.projectId));
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '选择指派人员',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        membersAsync.when(
          data: (members) {
            // 构建选项列表
            final List<DropdownMenuItem<String>> items = [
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
              // 添加项目成员选项
              ...members.map<DropdownMenuItem<String>>((member) {
                return DropdownMenuItem<String>(
                  value: member.id,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: member.isLead 
                          ? Colors.orange 
                          : Theme.of(context).colorScheme.primary,
                        child: Text(
                          member.name.isNotEmpty ? member.name[0] : '?',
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
              }),
            ];
            
            // 检查当前指派人是否在项目成员中，如果不在则设为未分配
            if (_selectedMemberId != null && _selectedMemberId!.isNotEmpty) {
              final memberExists = members.any((member) => member.id == _selectedMemberId);
              if (!memberExists) {
                // 如果当前选择的成员不在项目成员中，设为未分配
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _selectedMemberId = '';
                    });
                  }
                });
              }
            }
            
            return DropdownButtonFormField<String>(
              value: _selectedMemberId,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                hintText: '选择负责人',
                prefixIcon: const Icon(Icons.person),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              items: items,
              onChanged: (value) {
                setState(() {
                  _selectedMemberId = value;
                });
              },
            );
          },
          loading: () => DropdownButtonFormField<String>(
            value: null,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              hintText: '加载中...',
              prefixIcon: const Icon(Icons.person),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: const [],
            onChanged: null,
          ),
          error: (_, __) => DropdownButtonFormField<String>(
            value: null,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              hintText: '加载失败',
              prefixIcon: const Icon(Icons.person),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: const [],
            onChanged: null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDefect = widget.taskType == TaskType.bug;
    final title = isDefect ? '指派缺陷' : '指派任务';
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Row(
              children: [
                Icon(
                  Icons.person_add, 
                  size: 24,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 选择指派人员
            _buildAssigneeField(),
            const SizedBox(height: 24),

            // 指派评论
            Text(
              '指派评论',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            
            SimpleRichEditor(
              initialContent: _comment,
              placeholder: '添加指派评论（可选）...',
              height: 200,
              onChanged: (content) {
                setState(() {
                  _comment = content;
                });
              },
            ),
            const SizedBox(height: 24),

            // 按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: const Text('取消', style: TextStyle(fontSize: 14)),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _isLoading ? null : _assignTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('确认指派', style: TextStyle(fontSize: 14)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
