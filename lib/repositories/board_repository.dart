import '../data/board_api_client.dart';
import '../models/task_item.dart';

abstract class BoardRepository {
  Future<List<TaskItem>> fetchTasks({required DateTimeRangeValue range});

  Future<void> persistBoardChanges({
    required List<TaskItem> previousTasks,
    required List<TaskItem> nextTasks,
    required int movedTaskId,
    required DateTimeRangeValue range,
  });
}
