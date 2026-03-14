import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/navigation_provider.dart';
import '../models/project.dart';
import 'project_management_page.dart';
import '../screens/project_detail_screen.dart';
import '../screens/points_management_screen.dart';
import '../screens/points_formula_management_screen.dart';
import '../screens/personal_todo_screen.dart';
import '../screens/profile_screen.dart';

class ContentArea extends ConsumerWidget {
  final int selectedIndex;
  
  const ContentArea({
    super.key,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedProject = ref.watch(selectedProjectProvider);
    
    return Container(
      color: colorScheme.surface,
      child: _buildContentForIndex(context, ref, selectedIndex, selectedProject),
    );
  }

  Widget _buildContentForIndex(BuildContext context, WidgetRef ref, int index, Project? selectedProject) {
    // 如果切换到非项目管理页面，清空选中的项目
    if (index != 2 && selectedProject != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedProjectProvider.notifier).state = null;
      });
    }
    
    // 如果当前选中的是项目管理页面且有选中的项目，显示任务页面
    if (index == 2 && selectedProject != null) {
      return ProjectDetailScreen(project: selectedProject);
    }
    
    // 否则显示对应的页面
    switch (index) {
      case 0:
        return _buildDashboard(context);
      case 1:
        return _buildPersonalTodo(context, ref);
      case 2:
        return _buildProjectManagement(context);
      case 3:
        return _buildProductManagement(context);
      case 4:
        return _buildPointsSystem(context, ref);
      case 5:
        return _buildPersonalCenter(context);
      case 8:
        return _buildSystemSettings(context);
      default:
        return _buildDashboard(context);
    }
  }


  Widget _buildDashboard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '仪表板',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 24),
          // 统计卡片
          Row(
            children: [
              _buildStatCard(context, '总项目数', '12', Icons.folder, colorScheme.primary),
              const SizedBox(width: 16),
              _buildStatCard(context, '进行中任务', '28', Icons.task_alt, Colors.orange),
              const SizedBox(width: 16),
              _buildStatCard(context, '团队成员', '8', Icons.group, Colors.green),
              const SizedBox(width: 16),
              _buildStatCard(context, '个人积分', '1,250', Icons.stars, Colors.purple),
            ],
          ),
          const SizedBox(height: 32),
          // 最近活动
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildRecentActivity(context),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _buildQuickActions(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 20),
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
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '最近活动',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: 5,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '用户完成了任务 "设计登录页面"',
                            style: TextStyle(
                              fontSize: 14,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          '2小时前',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface.withOpacity(0.6),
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
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '快速操作',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            _buildQuickActionButton(context, '创建新项目', Icons.add, () {}),
            const SizedBox(height: 8),
            _buildQuickActionButton(context, '添加任务', Icons.task_alt, () {}),
            const SizedBox(height: 8),
            _buildQuickActionButton(context, '邀请成员', Icons.person_add, () {}),
            const SizedBox(height: 8),
            _buildQuickActionButton(context, '查看报表', Icons.analytics, () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return ListTile(
      leading: Icon(icon, size: 16, color: colorScheme.primary),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: colorScheme.onSurface,
        ),
      ),
      onTap: onTap,
      hoverColor: colorScheme.primary.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildPersonalTodo(BuildContext context, WidgetRef ref) {
    return const PersonalTodoScreen();
  }

  Widget _buildProjectManagement(BuildContext context) {
    return const ProjectManagementPage();
  }

  Widget _buildProductManagement(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Center(
      child: Text(
        '产品管理页面',
        style: TextStyle(fontSize: 24, color: colorScheme.onSurface),
      ),
    );
  }


  Widget _buildDataAnalytics(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Center(
      child: Text(
        '数据分析页面',
        style: TextStyle(fontSize: 24, color: colorScheme.onSurface),
      ),
    );
  }

  Widget _buildPointsSystem(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedSubPage = ref.watch(pointsManagementSubPageProvider);
    
    return Column(
      children: [
        // 子页面导航栏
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
              // 积分管理标签
              _buildSubPageTab(
                context,
                ref,
                '积分管理',
                0,
                selectedSubPage,
                colorScheme,
              ),
              const SizedBox(width: 16),
              // 积分公式管理标签
              _buildSubPageTab(
                context,
                ref,
                '积分公式管理',
                1,
                selectedSubPage,
                colorScheme,
              ),
              const Spacer(),
              // 页面说明
              Text(
                '积分系统管理',
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        
        // 子页面内容
        Expanded(
          child: _buildPointsSubPage(context, ref, selectedSubPage),
        ),
      ],
    );
  }

  Widget _buildSubPageTab(BuildContext context, WidgetRef ref, String title, int index, int selectedIndex, ColorScheme colorScheme) {
    final isSelected = selectedIndex == index;
    
    return GestureDetector(
      onTap: () {
        ref.read(pointsManagementSubPageProvider.notifier).state = index;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected 
              ? colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected 
                ? colorScheme.primary
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected 
                ? colorScheme.primary
                : colorScheme.onSurface.withOpacity(0.6),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildPointsSubPage(BuildContext context, WidgetRef ref, int subPageIndex) {
    switch (subPageIndex) {
      case 0:
        return const PointsManagementScreen();
      case 1:
        return const PointsFormulaManagementScreen();
      default:
        return const PointsManagementScreen();
    }
  }

  Widget _buildPersonalCenter(BuildContext context) {
    return const ProfileScreen();
  }

  Widget _buildSystemSettings(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Center(
      child: Text(
        '系统设置页面',
        style: TextStyle(fontSize: 24, color: colorScheme.onSurface),
      ),
    );
  }
}
