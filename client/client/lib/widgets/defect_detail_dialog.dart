import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../models/task.dart';
import '../models/task_history.dart';
import '../models/defect_remark.dart';
import '../providers/task_provider.dart';
import '../providers/task_history_provider.dart';
import '../providers/auth_provider.dart';
import '../services/manifest_service.dart';
import '../utils/color_extension.dart';
import '../widgets/task_history_widget.dart';
import 'assign_task_dialog.dart';
import 'edit_defect_dialog.dart';
import 'simple_rich_editor.dart';
import 'rich_text_display_widget.dart';
import 'attachment_display_widget.dart';

class DefectDetailDialog extends ConsumerStatefulWidget {
  final Task defect;

  const DefectDetailDialog({
    super.key,
    required this.defect,
  });

  @override
  ConsumerState<DefectDetailDialog> createState() => _DefectDetailDialogState();
}

class _DefectDetailDialogState extends ConsumerState<DefectDetailDialog> {
  late Task _currentDefect;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentDefect = widget.defect;
    // 加载历史记录
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(taskHistoryProvider(_currentDefect.id).notifier).loadForTask(_currentDefect.id);
    });
  }


  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            Column(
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
                        child: _buildMainContent(context, ref, colorScheme),
                      ),
                      
                      // 右侧属性面板
                      Container(
                        width: 300,
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
                          ),
                        ),
                        child: _buildAttributesPanel(context, colorScheme, ref),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            // 悬浮工具栏
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: _buildFloatingToolbar(context, colorScheme),
              ),
            ),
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
          Icon(
            _getDefectTypeIcon(_currentDefect.taskType),
            color: _currentDefect.taskType.colorHex.toColor(),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentDefect.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '缺陷编号: ${_currentDefect.id}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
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

  Widget _buildMainContent(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题显示
          _buildTitleDisplay(),
          const SizedBox(height: 16),
          
          // 描述显示
          _buildDescriptionDisplay(),
          const SizedBox(height: 16),
          
          // 附件显示
          AttachmentDisplayWidget(
            attachments: _currentDefect.attachments,
            bucketId: '68cd686d002a56394856',
          ),
          const SizedBox(height: 16),
          
          // 历史记录
          _buildHistorySection(context, ref),
        ],
      ),
    );
  }

  Widget _buildTitleDisplay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '标题',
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
          ),
          child: Text(
            _currentDefect.title,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionDisplay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '描述',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: 100,
            maxHeight: 300,
          ),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey.withOpacity(0.05),
          ),
          child: SimpleRichDisplay(
            content: _currentDefect.description.isEmpty ? '暂无描述' : _currentDefect.description,
          ),
        ),
      ],
    );
  }

  Widget _buildAttributesPanel(BuildContext context, ColorScheme colorScheme, WidgetRef ref) {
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
                  
                  // 负责人
                  _buildAssigneeField(context, ref),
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
                  const SizedBox(height: 16),
                  
                  // 进度
                  _buildProgressField(),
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
          '项目',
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
          ),
          child: const Text('敏捷示例项目'),
        ),
      ],
    );
  }

  Widget _buildTypeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '工作项类型',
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
          ),
          child: Row(
            children: [
              Icon(
                _getDefectTypeIcon(_currentDefect.taskType),
                size: 16,
                color: _currentDefect.taskType.colorHex.toColor(),
              ),
              const SizedBox(width: 8),
              Text(_currentDefect.taskType.displayName),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAssigneeField(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(projectMembersProvider(_currentDefect.projectsId));
    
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: membersAsync.when(
            data: (members) {
              if (_currentDefect.assignee.isEmpty) {
                return const Row(
                  children: [
                    Icon(Icons.person_off, size: 16, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('未分配'),
                  ],
                );
              }
              
              // 查找匹配的成员
              ProjectMember? member;
              try {
                member = members.firstWhere(
                  (m) => m.id == _currentDefect.assignee || m.name == _currentDefect.assignee,
                );
              } catch (e) {
                member = null;
              }
              
              if (member != null) {
                return Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: member.isLead ? Colors.orange : Theme.of(context).colorScheme.primary,
                      child: Text(
                        member.name.isNotEmpty ? member.name[0] : '?',
                        style: const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            member.name,
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (member.isLead)
                            Text(
                              '项目负责人',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                // 如果找不到匹配的成员，显示原始值
                return Row(
                  children: [
                    const Icon(Icons.person, size: 16),
                    const SizedBox(width: 8),
                    Text(_currentDefect.assignee),
                  ],
                );
              }
            },
            loading: () => const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Text('加载中...'),
              ],
            ),
            error: (error, stack) => Row(
              children: [
                const Icon(Icons.error, size: 16, color: Colors.red),
                const SizedBox(width: 8),
                Text('加载失败: $error'),
              ],
            ),
          ),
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, size: 16),
              const SizedBox(width: 8),
              Text(DateFormat('yyyy-MM-dd').format(_currentDefect.startTime)),
            ],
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, size: 16),
              const SizedBox(width: 8),
              Text(DateFormat('yyyy-MM-dd').format(_currentDefect.endTime)),
            ],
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _currentDefect.priority.colorHex.toColor(),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(_currentDefect.priority.displayName),
            ],
          ),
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _currentDefect.status.colorHex.toColor(),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(_currentDefect.status.displayName),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '进度',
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
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: _currentDefect.progress / 100,
                      backgroundColor: Colors.grey.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _currentDefect.progress >= 100 ? Colors.green : Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${_currentDefect.progress}%'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistorySection(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题和按钮
        Row(
          children: [
            const Text(
              '历史记录',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => _showAddRemarkDialog(context, ref),
              icon: const Icon(Icons.add_comment, size: 16),
              label: const Text('添加评论'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                textStyle: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                ref.read(taskHistoryProvider(_currentDefect.id).notifier).loadForTask(_currentDefect.id);
              },
              icon: const Icon(Icons.refresh, size: 20),
              tooltip: '刷新历史记录',
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // 历史记录内容（不包含标题）
        _buildHistoryContent(ref),
      ],
    );
  }

  Widget _buildHistoryContent(WidgetRef ref) {
    final historiesAsync = ref.watch(taskHistoryProvider(_currentDefect.id));
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: historiesAsync.when(
        data: (histories) {
          if (histories.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history,
                      size: 48,
                      color: Colors.grey.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '暂无历史记录',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: histories.map((history) => _buildHistoryItem(history)).toList(),
            ),
          );
        },
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('加载历史记录中...'),
              ],
            ),
          ),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red.withOpacity(0.6),
                ),
                const SizedBox(height: 16),
                Text(
                  '加载失败',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryItem(TaskHistory history) {
    final colorScheme = Theme.of(context).colorScheme;
    final actionColor = history.actionColorHex.toColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: actionColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 操作信息头部
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: actionColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  history.actionDisplayName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: actionColor,
                  ),
                ),
              ),
              Text(
                _formatDateTime(history.createdAt),
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // 操作描述（评论类型不显示描述）
          if (history.description.isNotEmpty && history.action != TaskHistoryAction.addComment)
            Text(
              history.description,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
              ),
            ),
          
          // 评论内容
          if (history.hasComment)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: colorScheme.outline.withOpacity(0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.comment,
                        size: 14,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '评论',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SimpleRichDisplay(
                    content: history.comment!,
                  ),
                ],
              ),
            ),
          
          // 用户信息
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.person,
                size: 12,
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
              const SizedBox(width: 4),
              Text(
                history.userName ?? '未知用户',
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    // 格式化时间部分
    final timeFormat = DateFormat('HH:mm');
    final timeStr = timeFormat.format(dateTime);
    
    if (dateOnly == today) {
      // 今天：显示"今天 HH:mm"
      return '今天 $timeStr';
    } else if (dateOnly == today.subtract(const Duration(days: 1))) {
      // 昨天：显示"昨天 HH:mm"
      return '昨天 $timeStr';
    } else if (dateTime.year == now.year) {
      // 今年：显示"MM-dd HH:mm"
      final dateFormat = DateFormat('MM-dd');
      return '${dateFormat.format(dateTime)} $timeStr';
    } else {
      // 其他年份：显示"yyyy-MM-dd HH:mm"
      final dateFormat = DateFormat('yyyy-MM-dd');
      return '${dateFormat.format(dateTime)} $timeStr';
    }
  }

  Widget _buildFloatingToolbar(BuildContext context, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildToolButton(
              context,
              icon: Icons.person_add,
              label: '指派',
              onPressed: () => _showAssignDialog(context),
            ),
            const SizedBox(width: 6),
            _buildToolButton(
              context,
              icon: Icons.close,
              label: '关闭',
              onPressed: () => _closeDefect(context),
            ),
            const SizedBox(width: 6),
            _buildToolButton(
              context,
              icon: Icons.play_arrow,
              label: '激活',
              onPressed: () => _activateDefect(context),
            ),
            const SizedBox(width: 6),
            _buildToolButton(
              context,
              icon: Icons.edit,
              label: '编辑',
              onPressed: () => _editDefect(context),
              isPrimary: true,
            ),
            const SizedBox(width: 6),
            _buildToolButton(
              context,
              icon: Icons.copy,
              label: '复制',
              onPressed: () => _copyDefect(context),
            ),
            const SizedBox(width: 6),
            _buildToolButton(
              context,
              icon: Icons.delete,
              label: '删除',
              onPressed: () => _deleteDefect(context),
              isDanger: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isPrimary = false,
    bool isDanger = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    
    Color backgroundColor;
    Color foregroundColor;
    
    if (isDanger) {
      backgroundColor = Colors.red;
      foregroundColor = Colors.white;
    } else if (isPrimary) {
      backgroundColor = colorScheme.primary;
      foregroundColor = Colors.white;
    } else {
      backgroundColor = colorScheme.surface;
      foregroundColor = colorScheme.onSurface;
    }
    
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: isPrimary || isDanger 
            ? BorderSide.none 
            : BorderSide(color: colorScheme.outline.withOpacity(0.3)),
        ),
      ),
    );
  }

  void _showAssignDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AssignTaskDialog(
        taskId: _currentDefect.id,
        projectId: _currentDefect.projectsId,
        currentAssigneeId: _currentDefect.assignee,
        taskType: _currentDefect.taskType,
        isDefect: true,
      ),
    );

    if (result == true && mounted) {
      // 指派成功，刷新缺陷数据
      await _refreshDefectData();
    }
  }

  String _getAssigneeName(String assigneeId) {
    // 这里应该根据assigneeId获取用户名，暂时返回ID
    // 在实际应用中，你可能需要维护一个用户ID到用户名的映射
    return assigneeId.isEmpty ? '未指派' : '用户$assigneeId';
  }

  Future<void> _refreshDefectData() async {
    try {
      final manifestService = ref.read(manifestServiceProvider);
      final updatedDefect = await manifestService.getTask(_currentDefect.id);
      
      if (mounted) {
        setState(() {
          _currentDefect = updatedDefect as Task;
        });
      }
    } catch (e) {
      print('刷新缺陷数据失败: $e');
    }
  }

  void _closeDefect(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('关闭缺陷'),
        content: const Text('确定要关闭这个缺陷吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 关闭详情弹窗
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('缺陷已关闭')),
              );
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _activateDefect(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('缺陷已激活')),
    );
  }

  void _editDefect(BuildContext context) {
    Navigator.of(context).pop(); // Close detail dialog
    showDialog(
      context: context,
      builder: (context) => EditDefectDialog(defect: _currentDefect),
    );
  }

  void _copyDefect(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('缺陷已复制到剪贴板')),
    );
  }

  void _deleteDefect(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除缺陷'),
        content: const Text('确定要删除这个缺陷吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 关闭详情弹窗
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('缺陷已删除')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  IconData _getDefectTypeIcon(TaskType type) {
    switch (type) {
      case TaskType.bug:
        return Icons.bug_report;
      case TaskType.task:
        return Icons.task;
    }
  }

  void _showAddRemarkDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _AddRemarkDialog(
        onAddRemark: (content) {
          _addRemark(context, ref, content);
        },
      ),
    );
  }

  void _addRemark(BuildContext context, WidgetRef ref, String remark) async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      // 获取当前用户信息
      final currentUser = ref.read(currentUserProvider);
      final userId = currentUser?['id'] as String?;
      
      print('🔍 添加评论时的用户信息: currentUser=$currentUser, userId=$userId');
      
      // 使用 TaskHistoryProvider 添加评论
      await ref.read(taskHistoryProvider(_currentDefect.id).notifier).addComment(
        taskId: _currentDefect.id,
        comment: remark,
        userId: userId,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('评论已添加')),
        );
      }
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加评论失败: $e')),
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

}

class _AddRemarkDialog extends StatefulWidget {
  final Function(String) onAddRemark;

  _AddRemarkDialog({
    required this.onAddRemark,
  });

  @override
  State<_AddRemarkDialog> createState() => _AddRemarkDialogState();
}

class _AddRemarkDialogState extends State<_AddRemarkDialog> {
  String _comment = "";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _addRemark() async {
    if (_comment.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请输入评论内容')),
        );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      widget.onAddRemark(_comment);
      
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加评论失败: $e')),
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

  @override
  Widget build(BuildContext context) {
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
                const Icon(Icons.add_comment, size: 24),
                const SizedBox(width: 12),
                const Text(
                  '添加评论',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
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

            // 富文本编辑器
            const Text(
              '评论内容',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            
            SimpleRichEditor(
              initialContent: _comment,
              placeholder: '请输入评论内容...',
              height: 300,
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
                  onPressed: _isLoading ? null : _addRemark,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('添加评论', style: TextStyle(fontSize: 14)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
