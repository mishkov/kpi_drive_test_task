import '../data/board_api_client.dart';
import '../models/task_item.dart';
import 'board_repository.dart';

class BoardRepositoryImpl implements BoardRepository {
  const BoardRepositoryImpl({required BoardApiClient apiClient})
    : _apiClient = apiClient;

  final BoardApiClient _apiClient;

  @override
  Future<List<TaskItem>> fetchTasks({required DateTimeRangeValue range}) async {
    final tasks = await _apiClient.fetchTasks(range: range);
    final missingHistoryIds = tasks.where((task) => task.historyId == null);
    if (missingHistoryIds.isEmpty) {
      return tasks;
    }

    final historyIds = await _apiClient.fetchTaskHistoryIds(
      taskIds: tasks.map((task) => task.id).toList(growable: false),
      range: range,
    );

    return tasks
        .map(
          (task) =>
              task.copyWith(historyId: historyIds[task.id] ?? task.historyId),
        )
        .toList(growable: false);
  }

  @override
  Future<void> persistBoardChanges({
    required List<TaskItem> previousTasks,
    required List<TaskItem> nextTasks,
    required int movedTaskId,
    required DateTimeRangeValue range,
  }) async {
    final previousMap = {for (final task in previousTasks) task.id: task};

    final nextMap = {for (final task in nextTasks) task.id: task};

    final movedTask = nextMap[movedTaskId];
    final previousTask = previousMap[movedTaskId];

    if (movedTask == null || previousTask == null) {
      return;
    }

    final movedTaskHistoryId = movedTask.historyId;
    if (movedTaskHistoryId == null) {
      throw StateError(
        'Swagger requires indicator_to_mo_hst_id for save_indicator_instance_field.',
      );
    }

    if (movedTask.parentId != previousTask.parentId) {
      await _apiClient.saveParent(
        taskId: movedTask.id,
        taskHistoryId: movedTaskHistoryId,
        parentId: movedTask.parentId,
        range: range,
      );
    }

    for (final nextTask in nextTasks) {
      final previous = previousMap[nextTask.id];
      if (previous == null || previous.order == nextTask.order) {
        continue;
      }

      await _apiClient.saveOrder(
        taskId: nextTask.id,
        taskHistoryId: nextTask.historyId,
        order: nextTask.order,
        range: range,
      );
    }
  }
}
