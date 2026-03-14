import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/project_provider.dart';
import '../providers/member_provider.dart';
import '../providers/organization_provider.dart';
import '../providers/auth_provider.dart';
import '../models/project.dart';

class AddProjectDialog extends ConsumerStatefulWidget {
  const AddProjectDialog({super.key});

  @override
  ConsumerState<AddProjectDialog> createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends ConsumerState<AddProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedProjectLead = '';
  DateTime? _startTime;
  DateTime? _endTime;
  List<String> _selectedMembers = [];
  String _selectedStatus = 'todo';
  String _selectedPriority = 'medium';

  @override
  void initState() {
    super.initState();
    // 当对话框打开时，如果有选择的组织，自动加载成员列表
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selectedOrganization = ref.read(selectedOrganizationProvider);
      if (selectedOrganization != null) {
        ref.read(memberListProvider.notifier).loadMembers();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedOrganization = ref.watch(selectedOrganizationProvider);
    final membersAsync = ref.watch(memberListProvider);
    final authState = ref.watch(authProvider);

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
                color: colorScheme.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: colorScheme.outline.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    color: colorScheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '新建项目',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: colorScheme.surface,
                      foregroundColor: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            
            // 表单内容
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 基本信息
                      _buildSectionTitle('基本信息'),
                      const SizedBox(height: 16),
                      
                      // 项目名称
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: '项目名称 *',
                          hintText: '请输入项目名称',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '项目名称不能为空';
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
                          hintText: '请输入项目描述（可选）',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      
                      // 项目状态和优先级
                      Row(
                        children: [
                          // 项目状态
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedStatus,
                              decoration: const InputDecoration(
                                labelText: '项目状态',
                                border: OutlineInputBorder(),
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
                          ),
                          const SizedBox(width: 16),
                          
                          // 项目优先级
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedPriority,
                              decoration: const InputDecoration(
                                labelText: '优先级',
                                border: OutlineInputBorder(),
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
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // 项目负责人
                      _buildSectionTitle('项目负责人'),
                      const SizedBox(height: 16),
                      
                      if (selectedOrganization == null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: colorScheme.outline.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: colorScheme.onSurface.withOpacity(0.6),
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '请先选择组织',
                                style: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        membersAsync.when(
                          data: (members) {
                            if (members.isEmpty) {
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: colorScheme.outline.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: colorScheme.onSurface.withOpacity(0.6),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '当前组织暂无成员，请先在个人中心添加成员',
                                      style: TextStyle(
                                        color: colorScheme.onSurface.withOpacity(0.6),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            
                            return DropdownButtonFormField<String>(
                              value: _selectedProjectLead.isEmpty ? null : _selectedProjectLead,
                              decoration: const InputDecoration(
                                labelText: '项目负责人 *',
                                border: OutlineInputBorder(),
                              ),
                              hint: const Text('请选择项目负责人'),
                              items: members.map((member) {
                                return DropdownMenuItem(
                                  value: member.userId,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: member.roleColor.withOpacity(0.1),
                                        child: Text(
                                          (member.userName ?? 'U').isNotEmpty 
                                              ? (member.userName!)[0].toUpperCase() 
                                              : 'U',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: member.roleColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Flexible(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(member.userName ?? '未知用户'),
                                            Text(
                                              member.roleDisplayName,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: colorScheme.onSurface.withOpacity(0.6),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedProjectLead = value ?? '';
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '请选择项目负责人';
                                }
                                return null;
                              },
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (_, __) => const Text('加载组织成员失败'),
                        ),
                      ],
                      const SizedBox(height: 24),
                      
                      // 时间设置
                      _buildSectionTitle('时间设置'),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          // 开始时间
                          Expanded(
                            child: InkWell(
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
                                ),
                                child: Text(
                                  _startTime != null
                                      ? '${_startTime!.year}年${_startTime!.month}月${_startTime!.day}日'
                                      : '请选择开始时间',
                                  style: TextStyle(
                                    color: _startTime != null
                                        ? colorScheme.onSurface
                                        : colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          
                          // 结束时间
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _endTime ?? (_startTime ?? DateTime.now()),
                                  firstDate: _startTime ?? DateTime(2020),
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
                                ),
                                child: Text(
                                  _endTime != null
                                      ? '${_endTime!.year}年${_endTime!.month}月${_endTime!.day}日'
                                      : '请选择结束时间',
                                  style: TextStyle(
                                    color: _endTime != null
                                        ? colorScheme.onSurface
                                        : colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // 成员设置
                      _buildSectionTitle('项目成员'),
                      const SizedBox(height: 8),
                      Text(
                        '选择项目成员（可选）',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // 成员选择
                      if (selectedOrganization == null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: colorScheme.outline.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: colorScheme.onSurface.withOpacity(0.6),
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '请先选择组织',
                                style: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        membersAsync.when(
                          data: (members) {
                            if (members.isEmpty) {
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: colorScheme.outline.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: colorScheme.onSurface.withOpacity(0.6),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '当前组织暂无成员，请先在个人中心添加成员',
                                      style: TextStyle(
                                        color: colorScheme.onSurface.withOpacity(0.6),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            
                            return Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: members.map((member) {
                                final isSelected = _selectedMembers.contains(member.userId);
                                return FilterChip(
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 12,
                                        backgroundColor: isSelected
                                            ? Colors.white
                                            : member.roleColor.withOpacity(0.1),
                                        child: Text(
                                          (member.userName ?? 'U').isNotEmpty 
                                              ? (member.userName!)[0].toUpperCase() 
                                              : 'U',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: isSelected
                                                ? member.roleColor
                                                : member.roleColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(member.userName ?? '未知用户'),
                                    ],
                                  ),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedMembers.add(member.userId);
                                      } else {
                                        _selectedMembers.remove(member.userId);
                                      }
                                    });
                                  },
                                  selectedColor: member.roleColor.withOpacity(0.2),
                                  checkmarkColor: member.roleColor,
                                );
                              }).toList(),
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (_, __) => const Text('加载组织成员失败'),
                        ),
                      ],
                      
                      if (_selectedMembers.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          '已选择 ${_selectedMembers.length} 名成员',
                          style: TextStyle(
                            fontSize: 14,
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            
            // 底部按钮
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border(
                  top: BorderSide(
                    color: colorScheme.outline.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: authState.isLoading ? null : () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: authState.isLoading ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: authState.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('创建项目'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
    );
  }

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      try {
        // 获取当前用户ID作为租户ID
        final authState = ref.read(authProvider);
        final userId = authState.user?['id'] as String?;
        
        if (userId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('用户未登录'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        // 创建新项目
        final newProject = Project(
          id: '', // 将由Appwrite生成
          name: _nameController.text,
          identifier: _generateProjectIdentifier(_nameController.text),
          description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
          projectLead: _selectedProjectLead,
          startTime: _startTime,
          endTime: _endTime,
          members: _selectedMembers,
          status: _selectedStatus,
          priority: _selectedPriority,
          createTime: DateTime.now(),
          updateTime: DateTime.now(),
        );

        // 保存到Appwrite数据库
        await ref.read(projectProvider.notifier).createProject(newProject);

        // 显示成功消息
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('项目 "${newProject.name}" 创建成功'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // 关闭弹窗
        if (mounted) {
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('创建项目失败: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  String _generateProjectIdentifier(String name) {
    // 简单的项目标识符生成逻辑
    final words = name.split(' ');
    if (words.length >= 2) {
      return '${words[0][0].toUpperCase()}${words[1][0].toUpperCase()}';
    } else {
      return name.substring(0, 2).toUpperCase();
    }
  }
}