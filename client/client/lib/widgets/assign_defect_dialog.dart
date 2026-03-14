import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart';
import '../services/manifest_service.dart';
import '../providers/task_provider.dart';
import 'enhanced_rich_text_editor.dart';

class AssignDefectDialog extends ConsumerStatefulWidget {
  final String defectId;
  final String projectId;
  final String currentAssigneeId;
  final String currentAssigneeName;

  const AssignDefectDialog({
    super.key,
    required this.defectId,
    required this.projectId,
    required this.currentAssigneeId,
    required this.currentAssigneeName,
  });

  @override
  ConsumerState<AssignDefectDialog> createState() => _AssignDefectDialogState();
}

class _AssignDefectDialogState extends ConsumerState<AssignDefectDialog> {
  String? _selectedMemberId;
  late QuillController _remarkController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _remarkController = QuillController.basic();
    _selectedMemberId = widget.currentAssigneeId.isNotEmpty ? widget.currentAssigneeId : null;
  }

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _assignDefect() async {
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
      final currentUser = await manifestService.getCurrentUser();
      final tenantId = currentUser['id'] as String?;
      
      if (tenantId == null) {
        throw Exception('无法获取当前用户ID');
      }

      // 获取项目成员信息
      final membersAsync = ref.read(projectMembersProvider(widget.projectId));
      final members = await membersAsync.when(
        data: (members) => members,
        loading: () => <ProjectMember>[],
        error: (_, __) => <ProjectMember>[],
      );

      final selectedMember = members.firstWhere(
        (member) => member.id == _selectedMemberId,
      );

      // 获取富文本内容
      final remarkContent = _remarkController.document.toPlainText().trim();
      final remarkJson = remarkContent.isNotEmpty 
          ? _remarkController.document.toDelta().toJson().toString()
          : null;

      // 更新任务分配者
      await manifestService.updateTask(
        widget.defectId,
        {
          'projectsId': widget.projectId, // 确保包含关系字段
          'assignee': _selectedMemberId!,
          'remarks': remarkJson,
        },
      );

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已指派给 ${selectedMember.name}')),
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
        const Text(
          '选择指派人员',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedMemberId,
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
              // 添加项目成员选项
              ...members.map<DropdownMenuItem<String>>((member) {
                return DropdownMenuItem<String>(
                  value: member.id,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: member.isLead ? Colors.orange : Colors.blue,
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
              }).toList(),
            ],
            loading: () => <DropdownMenuItem<String>>[],
            error: (_, __) => <DropdownMenuItem<String>>[],
          ),
          onChanged: (value) {
            setState(() {
              _selectedMemberId = value;
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Row(
              children: [
                const Icon(Icons.person_add, size: 28),
                const SizedBox(width: 12),
                const Text(
                  '指派缺陷',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 选择指派人员
            _buildAssigneeField(),
            const SizedBox(height: 32),

            // 指派备注
            const Text(
              '指派备注',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: EnhancedRichTextEditor(
                controller: _remarkController,
                placeholder: '添加指派备注（可选）',
                height: 200,
                onControllerChanged: (controller) {
                  // 可以在这里处理控制器变化
                },
              ),
            ),
            const SizedBox(height: 32),

            // 按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text('取消', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _assignDefect,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('确认指派', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
