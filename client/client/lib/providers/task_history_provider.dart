import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_history.dart';
import '../services/task_history_service.dart';
import '../services/manifest_service.dart';

// 任务历史记录状态管理
class TaskHistoryNotifier extends StateNotifier<AsyncValue<List<TaskHistory>>> {
  TaskHistoryNotifier(this._taskHistoryService) : super(const AsyncValue.data(<TaskHistory>[]));

  final TaskHistoryService _taskHistoryService;

  Future<void> loadForTask(String taskId) async {
    try {
      state = const AsyncValue.loading();
      final histories = await _taskHistoryService.getTaskHistories(taskId);
      state = AsyncValue.data(histories);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addComment({
    required String taskId,
    required String comment,
    String? userId,
  }) async {
    try {
      await _taskHistoryService.addComment(
        taskId: taskId,
        comment: comment,
        userId: userId,
      );
      // 重新加载历史记录
      await loadForTask(taskId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> recordStatusChange({
    required String taskId,
    required String oldStatus,
    required String newStatus,
    String? userId,
  }) async {
    try {
      await _taskHistoryService.recordStatusChange(
        taskId: taskId,
        oldStatus: oldStatus,
        newStatus: newStatus,
        userId: userId,
      );
      // 重新加载历史记录
      await loadForTask(taskId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> recordPriorityChange({
    required String taskId,
    required String oldPriority,
    required String newPriority,
    String? userId,
  }) async {
    try {
      await _taskHistoryService.recordPriorityChange(
        taskId: taskId,
        oldPriority: oldPriority,
        newPriority: newPriority,
        userId: userId,
      );
      // 重新加载历史记录
      await loadForTask(taskId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> recordAssign({
    required String taskId,
    required String oldAssignee,
    required String newAssignee,
    String? userId,
  }) async {
    try {
      await _taskHistoryService.recordAssign(
        taskId: taskId,
        oldAssignee: oldAssignee,
        newAssignee: newAssignee,
        userId: userId,
      );
      // 重新加载历史记录
      await loadForTask(taskId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> recordCreate({
    required String taskId,
    required String taskTitle,
    String? userId,
  }) async {
    try {
      await _taskHistoryService.recordCreate(
        taskId: taskId,
        taskTitle: taskTitle,
        userId: userId,
      );
      // 重新加载历史记录
      await loadForTask(taskId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> recordUpdate({
    required String taskId,
    required String description,
    String? userId,
  }) async {
    try {
      await _taskHistoryService.recordUpdate(
        taskId: taskId,
        description: description,
        userId: userId,
      );
      // 重新加载历史记录
      await loadForTask(taskId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> recordDelete({
    required String taskId,
    required String taskTitle,
    String? userId,
  }) async {
    try {
      await _taskHistoryService.recordDelete(
        taskId: taskId,
        taskTitle: taskTitle,
        userId: userId,
      );
      // 重新加载历史记录
      await loadForTask(taskId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// 任务历史记录提供者
final taskHistoryProvider = StateNotifierProvider.family<TaskHistoryNotifier, AsyncValue<List<TaskHistory>>, String>((ref, taskId) {
  final manifestService = ref.watch(manifestServiceProvider);
  final taskHistoryService = TaskHistoryService(manifestService);
  return TaskHistoryNotifier(taskHistoryService);
});

// 特定任务的历史记录提供者
final taskHistoryListProvider = Provider.family<AsyncValue<List<TaskHistory>>, String>((ref, taskId) {
  return ref.watch(taskHistoryProvider(taskId));
});
