import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/project.dart';
import '../providers/points_formula_provider.dart';
import '../models/points_formula.dart';
import '../services/points_calculation_service.dart';

class ProjectPointsScreen extends ConsumerWidget {
  final Project project;
  
  const ProjectPointsScreen({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 页面标题
          Row(
            children: [
              Icon(
                Icons.stars,
                color: colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                '项目积分',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
              if (project.pointsFormulaId != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colorScheme.primary.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.functions,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '已绑定积分公式',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning,
                        size: 16,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '未绑定积分公式',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          
          // 积分统计卡片
          _buildPointsStatsCards(context, ref, colorScheme),
          const SizedBox(height: 24),
          
          // 成员积分列表
          Expanded(
            child: _buildMemberPointsList(context, ref, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildPointsStatsCards(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    final memberPointsAsync = ref.watch(projectMemberPointsProvider(project.id));
    
    return memberPointsAsync.when(
      data: (memberPoints) {
        final totalPoints = memberPoints.fold<int>(0, (sum, member) => sum + member.calculatedPoints);
        final activeMembers = memberPoints.length;
        final avgPoints = activeMembers > 0 ? totalPoints / activeMembers : 0;
        
        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                '项目总积分',
                totalPoints.toString(),
                Icons.stars,
                Colors.purple,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                '活跃成员',
                activeMembers.toString(),
                Icons.people,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                '本月新增',
                '320', // TODO: 计算本月新增积分
                Icons.trending_up,
                Colors.green,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                '平均得分',
                avgPoints.toStringAsFixed(0),
                Icons.analytics,
                Colors.orange,
              ),
            ),
          ],
        );
      },
      loading: () => Row(
        children: [
          Expanded(child: _buildStatCard(context, '项目总积分', '...', Icons.stars, Colors.purple)),
          const SizedBox(width: 16),
          Expanded(child: _buildStatCard(context, '活跃成员', '...', Icons.people, Colors.blue)),
          const SizedBox(width: 16),
          Expanded(child: _buildStatCard(context, '本月新增', '...', Icons.trending_up, Colors.green)),
          const SizedBox(width: 16),
          Expanded(child: _buildStatCard(context, '平均得分', '...', Icons.analytics, Colors.orange)),
        ],
      ),
      error: (error, stack) => Row(
        children: [
          Expanded(child: _buildStatCard(context, '项目总积分', '错误', Icons.stars, Colors.red)),
          const SizedBox(width: 16),
          Expanded(child: _buildStatCard(context, '活跃成员', '错误', Icons.people, Colors.red)),
          const SizedBox(width: 16),
          Expanded(child: _buildStatCard(context, '本月新增', '错误', Icons.trending_up, Colors.red)),
          const SizedBox(width: 16),
          Expanded(child: _buildStatCard(context, '平均得分', '错误', Icons.analytics, Colors.red)),
        ],
      ),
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
            color: colorScheme.shadow.withOpacity(0.05),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberPointsList(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    final memberPointsAsync = ref.watch(projectMemberPointsProvider(project.id));
    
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
          // 表头
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.surface.withOpacity(0.5),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    '排名',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    '成员',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '积分',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '完成任务',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '平均分',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '公式',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 成员列表
          Expanded(
            child: memberPointsAsync.when(
              data: (memberPoints) {
                if (memberPoints.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: colorScheme.onSurface.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '暂无成员数据',
                          style: TextStyle(
                            color: colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  itemCount: memberPoints.length,
                  itemBuilder: (context, index) {
                    final member = memberPoints[index];
                    final rank = index + 1;
                    final avgPoints = member.totalTasks > 0 
                        ? member.calculatedPoints / member.totalTasks 
                        : 0.0;
                    
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          // 排名
                          Expanded(
                            flex: 1,
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: rank <= 3 ? Colors.amber : colorScheme.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: rank <= 3 ? null : Border.all(
                                      color: colorScheme.outline.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      rank.toString(),
                                      style: TextStyle(
                                        color: rank <= 3 ? Colors.white : colorScheme.onSurface,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                if (rank <= 3) ...[
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.emoji_events,
                                    size: 16,
                                    color: Colors.amber,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // 成员信息
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: colorScheme.primary.withOpacity(0.1),
                                  child: Text(
                                    member.memberName.isNotEmpty ? member.memberName[0] : 'U',
                                    style: TextStyle(
                                      color: colorScheme.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            member.memberName,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: colorScheme.onSurface,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (member.memberId == project.projectLead) ...[
                                            const SizedBox(width: 4),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                              decoration: BoxDecoration(
                                                color: colorScheme.primary.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                '负责人',
                                                style: TextStyle(
                                                  fontSize: 8,
                                                  color: colorScheme.primary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        'ID: ${member.memberId.substring(0, 8)}...',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: colorScheme.onSurface.withOpacity(0.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // 积分
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${member.calculatedPoints}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          // 完成任务数
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${member.completedTasks}/${member.totalTasks}',
                              style: TextStyle(
                                color: colorScheme.onSurface.withOpacity(0.8),
                              ),
                            ),
                          ),
                          // 平均分
                          Expanded(
                            flex: 2,
                            child: Text(
                              avgPoints.toStringAsFixed(1),
                              style: TextStyle(
                                color: colorScheme.onSurface.withOpacity(0.8),
                              ),
                            ),
                          ),
                          // 公式
                          Expanded(
                            flex: 2,
                            child: Text(
                              member.formulaUsed ?? '默认',
                              style: TextStyle(
                                color: member.formulaUsed != null 
                                    ? colorScheme.primary 
                                    : colorScheme.onSurface.withOpacity(0.6),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '加载积分数据失败',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: TextStyle(
                        color: Colors.red.withOpacity(0.7),
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
