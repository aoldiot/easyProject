import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import 'split_gantt_board.dart';

// Gantt chart configuration
class GanttConfig {
  final double rowHeight;
  final double dayWidth;
  final DateTime startDate;
  final DateTime endDate;
  final bool showWeekends;
  final bool showCriticalPath;

  const GanttConfig({
    this.rowHeight = 40.0,
    this.dayWidth = 30.0,
    required this.startDate,
    required this.endDate,
    this.showWeekends = true,
    this.showCriticalPath = false,
  });
}

// Selected task provider
final selectedTaskIdProvider = StateProvider<String?>((ref) => null);

// Gantt chart scroll controller - using StateProvider to maintain single instance
final ganttScrollControllerProvider = StateProvider<ScrollController>((ref) {
  return ScrollController();
});

// Timeline scale provider (day, week, month)
final timelineScaleProvider = StateProvider<TimelineScale>((ref) => TimelineScale.day);

enum TimelineScale {
  day('日'),
  week('周'),
  month('月');

  const TimelineScale(this.displayName);
  final String displayName;
}

class GanttChart extends ConsumerWidget {
  final List<Task> tasks;
  final GanttConfig config;
  final Function(Task)? onTaskSelected;

  const GanttChart({
    super.key,
    required this.tasks,
    required this.config,
    this.onTaskSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedTaskId = ref.watch(selectedTaskIdProvider);
    final timelineScale = ref.watch(timelineScaleProvider);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          left: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        controller: ref.watch(ganttScrollControllerProvider),
        physics: const ClampingScrollPhysics(),
        child: SizedBox(
          width: _calculateTotalWidth(),
          child: Column(
            children: [
              // Timeline header - fixed height
              _buildTimelineHeader(context, ref, colorScheme, timelineScale),
              
              // Gantt chart content
              _buildGanttContent(context, ref, colorScheme, selectedTaskId),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineHeader(BuildContext context, WidgetRef ref, ColorScheme colorScheme, TimelineScale scale) {
    final days = _generateTimelineDays(scale);
    
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Month headers
          ...days.map((day) => _buildTimelineHeaderCell(context, day, colorScheme, scale)),
        ],
      ),
    );
  }

  Widget _buildTimelineHeaderCell(BuildContext context, DateTime date, ColorScheme colorScheme, TimelineScale scale) {
    final isWeekend = date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
    final isToday = _isSameDay(date, DateTime.now());
    
    return Container(
      width: config.dayWidth,
      decoration: BoxDecoration(
        color: isToday 
          ? colorScheme.primary.withOpacity(0.1)
          : isWeekend && !config.showWeekends
            ? colorScheme.surface.withOpacity(0.5)
            : null,
        border: Border(
          right: BorderSide(
            color: colorScheme.outline.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _formatTimelineDate(date, scale),
            style: TextStyle(
              fontSize: 12,
              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              color: isToday 
                ? colorScheme.primary
                : isWeekend && !config.showWeekends
                  ? colorScheme.onSurface.withOpacity(0.4)
                  : colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          if (scale == TimelineScale.day)
            Text(
              _getWeekdayName(date.weekday),
              style: TextStyle(
                fontSize: 10,
                color: isWeekend && !config.showWeekends
                  ? colorScheme.onSurface.withOpacity(0.3)
                  : colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGanttContent(BuildContext context, WidgetRef ref, ColorScheme colorScheme, String? selectedTaskId) {
    return Expanded(
      child: ListView.builder(
        controller: ref.watch(ganttVerticalScrollControllerProvider),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return _buildTaskRow(context, ref, task, colorScheme, selectedTaskId);
        },
      ),
    );
  }

  Widget _buildTaskRow(BuildContext context, WidgetRef ref, Task task, ColorScheme colorScheme, String? selectedTaskId) {
    final isSelected = selectedTaskId == task.id;
    final taskBar = _buildTaskBar(context, task, colorScheme, isSelected);
    
    return GestureDetector(
      onTap: () {
        ref.read(selectedTaskIdProvider.notifier).state = task.id;
        onTaskSelected?.call(task);
      },
      child: Container(
        height: config.rowHeight,
        decoration: BoxDecoration(
          color: isSelected 
            ? colorScheme.primary.withOpacity(0.05)
            : null,
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: Stack(
          children: [
            // Background grid
            _buildBackgroundGrid(colorScheme),
            
            // Task bar
            taskBar,
            
            // Progress indicator
            if (task.progress > 0)
              _buildProgressIndicator(task, colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskBar(BuildContext context, Task task, ColorScheme colorScheme, bool isSelected) {
    final startOffset = _calculateDateOffset(task.startTime);
    final duration = task.endTime.difference(task.startTime).inDays + 1;
    final barWidth = duration * config.dayWidth;
    
    return Positioned(
      left: startOffset,
      top: 8,
      child: Container(
        width: barWidth,
        height: config.rowHeight - 16,
        decoration: BoxDecoration(
          color: _getTaskBarColor(task, colorScheme, isSelected),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected 
              ? colorScheme.primary
              : _getTaskBarColor(task, colorScheme, false).withOpacity(0.8),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              if (task.icon != null) ...[
                Text(task.icon!, style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSelected 
                      ? colorScheme.primary
                      : Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(Task task, ColorScheme colorScheme) {
    final startOffset = _calculateDateOffset(task.startTime);
    final duration = task.endTime.difference(task.startTime).inDays + 1;
    final barWidth = duration * config.dayWidth;
    final progressWidth = barWidth * (task.progress / 100);
    
    return Positioned(
      left: startOffset,
      top: 8,
      child: Container(
        width: progressWidth,
        height: config.rowHeight - 16,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.3),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildBackgroundGrid(ColorScheme colorScheme) {
    // Use the same date calculation as other methods
    final startOfDay = DateTime(config.startDate.year, config.startDate.month, config.startDate.day);
    final endOfDay = DateTime(config.endDate.year, config.endDate.month, config.endDate.day);
    final totalDays = endOfDay.difference(startOfDay).inDays + 1;
    
    return Row(
      children: List.generate(totalDays, (index) {
        final date = startOfDay.add(Duration(days: index));
        final isWeekend = date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
        
        return Container(
          width: config.dayWidth,
          decoration: BoxDecoration(
            color: isWeekend && !config.showWeekends
              ? colorScheme.surface.withOpacity(0.3)
              : null,
            border: Border(
              right: BorderSide(
                color: colorScheme.outline.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),
        );
      }),
    );
  }

  Color _getTaskBarColor(Task task, ColorScheme colorScheme, bool isSelected) {
    if (isSelected) {
      return colorScheme.primary;
    }
    
    switch (task.status) {
      case TaskStatus.todo:
        return Colors.grey.shade600;
      case TaskStatus.inProgress:
        return Colors.blue.shade600;
      case TaskStatus.completed:
        return Colors.green.shade600;
      case TaskStatus.blocked:
        return Colors.red.shade600;
      case TaskStatus.cancelled:
        return Colors.grey.shade400;
      case TaskStatus.closed:
        return Colors.grey.shade700;
    }
  }

  double _calculateDateOffset(DateTime date) {
    // Use the same date calculation as _generateTimelineDays and _calculateTotalWidth
    final startOfDay = DateTime(config.startDate.year, config.startDate.month, config.startDate.day);
    final targetDate = DateTime(date.year, date.month, date.day);
    final daysDiff = targetDate.difference(startOfDay).inDays;
    return daysDiff * config.dayWidth;
  }

  double _calculateTotalWidth() {
    // Use the same date calculation as _generateTimelineDays
    final startOfDay = DateTime(config.startDate.year, config.startDate.month, config.startDate.day);
    final endOfDay = DateTime(config.endDate.year, config.endDate.month, config.endDate.day);
    final totalDays = endOfDay.difference(startOfDay).inDays + 1;
    return totalDays * config.dayWidth;
  }

  List<DateTime> _generateTimelineDays(TimelineScale scale) {
    final days = <DateTime>[];
    var current = DateTime(config.startDate.year, config.startDate.month, config.startDate.day);
    final end = DateTime(config.endDate.year, config.endDate.month, config.endDate.day);
    
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      days.add(current);
      current = current.add(const Duration(days: 1));
    }
    
    return days;
  }

  String _formatTimelineDate(DateTime date, TimelineScale scale) {
    switch (scale) {
      case TimelineScale.day:
        return '${date.day}';
      case TimelineScale.week:
        return 'W${_getWeekOfYear(date)}';
      case TimelineScale.month:
        return '${date.month}月';
    }
  }

  String _getWeekdayName(int weekday) {
    const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    return weekdays[weekday - 1];
  }

  int _getWeekOfYear(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysSinceFirstDay = date.difference(firstDayOfYear).inDays;
    return (daysSinceFirstDay / 7).ceil();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
}
