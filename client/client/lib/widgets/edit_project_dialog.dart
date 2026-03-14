import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/project_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/points_formula_provider.dart';
import '../models/project.dart';
import '../models/points_formula.dart';

class EditProjectDialog extends ConsumerStatefulWidget {
  final Project project;
  
  const EditProjectDialog({
    super.key,
    required this.project,
  });

  @override
  ConsumerState<EditProjectDialog> createState() => _EditProjectDialogState();
}

class _EditProjectDialogState extends ConsumerState<EditProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late String _selectedProjectLead;
  DateTime? _startTime;
  DateTime? _endTime;
  late List<String> _selectedMembers;
  late String _selectedStatus;
  late String _selectedPriority;
  String? _selectedPointsFormulaId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.project.name);
    _descriptionController = TextEditingController(text: widget.project.description ?? '');
    _selectedProjectLead = widget.project.projectLead ?? '';
    _startTime = widget.project.startTime;
    _endTime = widget.project.endTime;
    _selectedMembers = List.from(widget.project.members);
    _selectedStatus = widget.project.status;
    _selectedPriority = widget.project.priority;
    // 如果 pointsFormulaId 不为空，暂时设为 null，稍后在 build 中验证
    _selectedPointsFormulaId = widget.project.pointsFormulaId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final membersAsync = ref.watch(allTeamMembersProvider);
    final authState = ref.watch(authProvider);
    final pointsFormulas = ref.watch(pointsFormulasProvider);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题栏
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.edit,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '编辑项目',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // 表单内容
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 项目名称
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: '项目名称 *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.folder_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '请输入项目名称';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 项目描述
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: '项目描述',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      
                      // 项目负责人
                      DropdownButtonFormField<String>(
                        value: _selectedProjectLead.isEmpty ? null : _selectedProjectLead,
                        decoration: const InputDecoration(
                          labelText: '项目负责人',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        items: membersAsync.when(
                          data: (members) => [
                            const DropdownMenuItem<String>(
                              value: '',
                              child: Text('未选择'),
                            ),
                            ...members.map((member) => DropdownMenuItem<String>(
                              value: member.id,
                              child: Text(member.name),
                            )),
                          ],
                          loading: () => [const DropdownMenuItem<String>(
                            value: '',
                            child: Text('加载中...'),
                          )],
                          error: (_, __) => [const DropdownMenuItem<String>(
                            value: '',
                            child: Text('加载失败'),
                          )],
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedProjectLead = value ?? '';
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 开始时间
                      InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _startTime ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (date != null) {
                            setState(() {
                              _startTime = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: '开始时间',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            _startTime != null
                                ? '${_startTime!.year}-${_startTime!.month.toString().padLeft(2, '0')}-${_startTime!.day.toString().padLeft(2, '0')}'
                                : '选择开始时间',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // 结束时间
                      InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _endTime ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (date != null) {
                            setState(() {
                              _endTime = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: '结束时间',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            _endTime != null
                                ? '${_endTime!.year}-${_endTime!.month.toString().padLeft(2, '0')}-${_endTime!.day.toString().padLeft(2, '0')}'
                                : '选择结束时间',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // 项目状态
                      DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: '项目状态',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.flag),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'todo', child: Text('待办')),
                          DropdownMenuItem(value: 'inProgress', child: Text('进行中')),
                          DropdownMenuItem(value: 'done', child: Text('已完成')),
                          DropdownMenuItem(value: 'blocked', child: Text('已阻塞')),
                          DropdownMenuItem(value: 'cancelled', child: Text('已取消')),
                          DropdownMenuItem(value: 'closed', child: Text('已关闭')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value ?? 'todo';
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 项目优先级
                      DropdownButtonFormField<String>(
                        value: _selectedPriority,
                        decoration: const InputDecoration(
                          labelText: '项目优先级',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.priority_high),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'low', child: Text('低')),
                          DropdownMenuItem(value: 'medium', child: Text('中')),
                          DropdownMenuItem(value: 'high', child: Text('高')),
                          DropdownMenuItem(value: 'urgent', child: Text('紧急')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedPriority = value ?? 'medium';
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 积分公式绑定
                      Builder(
                        builder: (context) {
                          // 验证当前选中的 pointsFormulaId 是否在可用列表中
                          final availableFormulaIds = pointsFormulas
                              .where((formula) => formula.isActive)
                              .map((formula) => formula.id)
                              .toSet();
                          
                          // 如果当前值不在可用列表中，重置为 null
                          String? validValue = _selectedPointsFormulaId;
                          if (_selectedPointsFormulaId != null && 
                              !availableFormulaIds.contains(_selectedPointsFormulaId)) {
                            validValue = null;
                            // 在下一帧更新状态，避免在 build 期间调用 setState
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted && _selectedPointsFormulaId != null) {
                                setState(() {
                                  _selectedPointsFormulaId = null;
                                });
                              }
                            });
                          }
                          
                          return DropdownButtonFormField<String?>(
                            value: validValue,
                            decoration: const InputDecoration(
                              labelText: '积分计算公式（可选）',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.functions),
                              helperText: '选择项目绑定的积分计算公式',
                            ),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('不绑定积分公式'),
                              ),
                              ...pointsFormulas.where((formula) => formula.isActive).map((formula) => 
                                DropdownMenuItem<String?>(
                                  value: formula.id,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(formula.name),
                                      Text(
                                        formula.description,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedPointsFormulaId = value;
                              });
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      
                      // 按钮
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('取消'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _saveProject,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('保存'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final updatedProject = widget.project.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        projectLead: _selectedProjectLead.isEmpty ? null : _selectedProjectLead,
        startTime: _startTime,
        endTime: _endTime,
        members: _selectedMembers,
        status: _selectedStatus,
        priority: _selectedPriority,
        pointsFormulaId: _selectedPointsFormulaId,
        updateTime: DateTime.now(),
      );

      await ref.read(projectProvider.notifier).updateProject(updatedProject);
      
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('项目更新成功')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('更新失败: $e')),
        );
      }
    }
  }
}
