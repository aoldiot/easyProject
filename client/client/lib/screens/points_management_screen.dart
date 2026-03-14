import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PointsManagementScreen extends ConsumerWidget {
  const PointsManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      children: [
        // 顶部工具栏
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: colorScheme.outline.withOpacity(0.2),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // 页面标题
              Text(
                '积分管理',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              // 操作按钮
              _buildActionButtons(context, ref, colorScheme),
            ],
          ),
        ),
        
        // 主要内容区域
        Expanded(
          child: _buildMainContent(context, ref),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    return Row(
      children: [
        // 导出按钮
        OutlinedButton.icon(
          onPressed: () {
            // 导出积分数据
          },
          icon: const Icon(Icons.download, size: 16),
          label: const Text('导出'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(width: 8),
        
        // 刷新按钮
        OutlinedButton.icon(
          onPressed: () {
            // 刷新数据
          },
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('刷新'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(width: 8),
        
        // 筛选按钮
        OutlinedButton.icon(
          onPressed: () {
            _showFilterDialog(context, ref);
          },
          icon: const Icon(Icons.filter_list, size: 16),
          label: const Text('筛选'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 统计卡片
          _buildStatsCards(context, colorScheme),
          
          const SizedBox(height: 24),
          
          // 积分记录表格
          Expanded(
            child: _buildPointsTable(context, ref, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            '总积分',
            '12,580',
            Icons.stars,
            Colors.amber,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            context,
            '本月获得',
            '1,250',
            Icons.trending_up,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            context,
            '本月消费',
            '800',
            Icons.trending_down,
            Colors.red,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            context,
            '活跃用户',
            '156',
            Icons.people,
            Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointsTable(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    // 模拟数据
    final pointsData = [
      {
        'user': '张三',
        'department': '技术部',
        'totalPoints': '2,580',
        'monthlyEarned': '320',
        'monthlySpent': '150',
        'status': '活跃',
      },
      {
        'user': '李四',
        'department': '产品部',
        'totalPoints': '1,890',
        'monthlyEarned': '280',
        'monthlySpent': '200',
        'status': '活跃',
      },
      {
        'user': '王五',
        'department': '设计部',
        'totalPoints': '3,120',
        'monthlyEarned': '450',
        'monthlySpent': '100',
        'status': '活跃',
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          // 表格头部
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: Text('用户', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('部门', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('总积分', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('本月获得', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('本月消费', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('状态', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('操作', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
              ],
            ),
          ),
          
          // 表格内容
          Expanded(
            child: ListView.builder(
              itemCount: pointsData.length,
              itemBuilder: (context, index) {
                final data = pointsData[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: colorScheme.outline.withOpacity(0.1),
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: colorScheme.primary.withOpacity(0.1),
                              child: Text(
                                data['user']![0],
                                style: TextStyle(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(data['user']!, style: TextStyle(color: colorScheme.onSurface)),
                          ],
                        ),
                      ),
                      Expanded(child: Text(data['department']!, style: TextStyle(color: colorScheme.onSurface))),
                      Expanded(child: Text(data['totalPoints']!, style: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w600))),
                      Expanded(child: Text(data['monthlyEarned']!, style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600))),
                      Expanded(child: Text(data['monthlySpent']!, style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600))),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            data['status']!,
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                // 查看详情
                              },
                              icon: const Icon(Icons.visibility, size: 16),
                              tooltip: '查看详情',
                            ),
                            IconButton(
                              onPressed: () {
                                // 编辑积分
                              },
                              icon: const Icon(Icons.edit, size: 16),
                              tooltip: '编辑积分',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('筛选条件'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 部门筛选
            DropdownButtonFormField<String?>(
              value: null,
              decoration: const InputDecoration(labelText: '部门'),
              items: [
                const DropdownMenuItem(value: null, child: Text('全部部门')),
                const DropdownMenuItem(value: 'tech', child: Text('技术部')),
                const DropdownMenuItem(value: 'product', child: Text('产品部')),
                const DropdownMenuItem(value: 'design', child: Text('设计部')),
              ],
              onChanged: (value) {
                // 处理部门筛选
              },
            ),
            const SizedBox(height: 16),
            
            // 状态筛选
            DropdownButtonFormField<String?>(
              value: null,
              decoration: const InputDecoration(labelText: '状态'),
              items: [
                const DropdownMenuItem(value: null, child: Text('全部状态')),
                const DropdownMenuItem(value: 'active', child: Text('活跃')),
                const DropdownMenuItem(value: 'inactive', child: Text('非活跃')),
              ],
              onChanged: (value) {
                // 处理状态筛选
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}
