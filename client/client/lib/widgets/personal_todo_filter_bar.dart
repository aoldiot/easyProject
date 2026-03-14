import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/personal_todo_provider.dart';

class PersonalTodoFilterBar extends ConsumerWidget {
  const PersonalTodoFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final searchKeyword = ref.watch(personalTodoSearchKeywordProvider);
    final statusFilter = ref.watch(personalTodoFilterStatusProvider);
    final priorityFilter = ref.watch(personalTodoFilterPriorityProvider);
    final typeFilter = ref.watch(personalTodoFilterTypeProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // 搜索框
            Expanded(
              flex: 2,
              child: TextField(
                decoration: InputDecoration(
                  hintText: '搜索待办事项...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchKeyword.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            ref.read(personalTodoSearchKeywordProvider.notifier).state = '';
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: (value) {
                  ref.read(personalTodoSearchKeywordProvider.notifier).state = value;
                },
              ),
            ),
            const SizedBox(width: 16),
            
            // 状态筛选
            SizedBox(
              width: 120,
              child: _buildFilterDropdown<TodoStatus>(
                context,
                ref,
                '状态',
                statusFilter,
                personalTodoFilterStatusProvider,
                TodoStatus.values,
                (status) => status.displayName,
              ),
            ),
            const SizedBox(width: 12),
            
            // 优先级筛选
            SizedBox(
              width: 120,
              child: _buildFilterDropdown<TodoPriority>(
                context,
                ref,
                '优先级',
                priorityFilter,
                personalTodoFilterPriorityProvider,
                TodoPriority.values,
                (priority) => priority.displayName,
              ),
            ),
            const SizedBox(width: 12),
            
            // 类型筛选
            SizedBox(
              width: 120,
              child: _buildFilterDropdown<TodoType>(
                context,
                ref,
                '类型',
                typeFilter,
                personalTodoFilterTypeProvider,
                TodoType.values,
                (type) => type.displayName,
              ),
            ),
            const SizedBox(width: 12),
            
            // 清除筛选按钮
            ElevatedButton.icon(
              onPressed: () {
                ref.read(personalTodoFilterStatusProvider.notifier).state = null;
                ref.read(personalTodoFilterPriorityProvider.notifier).state = null;
                ref.read(personalTodoFilterTypeProvider.notifier).state = null;
              },
              icon: const Icon(Icons.clear_all, size: 16),
              label: const Text('清除'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.surface,
                foregroundColor: colorScheme.onSurface,
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDropdown<T>(
    BuildContext context,
    WidgetRef ref,
    String label,
    T? currentValue,
    StateProvider<T?> provider,
    List<T> options,
    String Function(T) displayText,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onSurface.withOpacity(0.6),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<T>(
          value: currentValue,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
          hint: Text('全部$label'),
          items: [
            DropdownMenuItem<T>(
              value: null,
              child: Text('全部$label'),
            ),
            ...options.map((option) => DropdownMenuItem<T>(
              value: option,
              child: Text(displayText(option)),
            )),
          ],
          onChanged: (value) {
            ref.read(provider.notifier).state = value;
          },
        ),
      ],
    );
  }
}
