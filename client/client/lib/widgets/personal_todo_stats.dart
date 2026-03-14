import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/personal_todo_provider.dart';

class PersonalTodoStats extends ConsumerWidget {
  const PersonalTodoStats({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personalTodosAsync = ref.watch(currentUserPersonalTodosProvider);
    final colorScheme = Theme.of(context).colorScheme;
    
    return personalTodosAsync.when(
      data: (personalTodos) {
        return Row(
          children: [
            _buildStatCard(
              context,
              '总待办',
              personalTodos.totalTodos.toString(),
              Icons.assignment,
              colorScheme.primary,
            ),
            const SizedBox(width: 16),
            _buildStatCard(
              context,
              '任务',
              personalTodos.totalTasks.toString(),
              Icons.task_alt,
              Colors.blue,
            ),
            const SizedBox(width: 16),
            _buildStatCard(
              context,
              '缺陷',
              personalTodos.totalDefects.toString(),
              Icons.bug_report,
              Colors.red,
            ),
            const SizedBox(width: 16),
            _buildStatCard(
              context,
              '紧急',
              personalTodos.urgentTodos.toString(),
              Icons.priority_high,
              Colors.orange,
            ),
          ],
        );
      },
      loading: () => Row(
        children: [
          _buildStatCard(context, '总待办', '...', Icons.assignment, colorScheme.primary),
          const SizedBox(width: 16),
          _buildStatCard(context, '任务', '...', Icons.task_alt, Colors.blue),
          const SizedBox(width: 16),
          _buildStatCard(context, '缺陷', '...', Icons.bug_report, Colors.red),
          const SizedBox(width: 16),
          _buildStatCard(context, '紧急', '...', Icons.priority_high, Colors.orange),
        ],
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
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
              const SizedBox(height: 8),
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
}
