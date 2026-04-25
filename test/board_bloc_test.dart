import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kpi_drive_test_task/data/board_api_client.dart';
import 'package:kpi_drive_test_task/models/task_item.dart';
import 'package:kpi_drive_test_task/repositories/board_repository.dart';
import 'package:kpi_drive_test_task/ui/board/bloc/board_bloc.dart';

void main() {
  test('passes pre-move tasks into persistBoardChanges', () async {
    final initialTasks = [
      const TaskItem(
        id: 1,
        historyId: 101,
        parentId: 10,
        parentName: 'Column',
        name: 'First',
        order: 1,
      ),
      const TaskItem(
        id: 2,
        historyId: 102,
        parentId: 10,
        parentName: 'Column',
        name: 'Second',
        order: 2,
      ),
    ];

    final repository = _FakeBoardRepository(initialTasks);
    final bloc = BoardBloc(repository: repository);

    addTearDown(bloc.close);

    bloc.add(const BoardRequested());
    await repository.fetchCompleter.future;

    bloc.add(
      const BoardTaskMoved(
        oldColumnIndex: 0,
        oldItemIndex: 1,
        newColumnIndex: 0,
        newItemIndex: 0,
      ),
    );
    await repository.persistCompleter.future;

    expect(repository.persistPreviousTasks, initialTasks);
    expect(
      repository.persistNextTasks,
      [
        initialTasks[1].copyWith(order: 1),
        initialTasks[0].copyWith(order: 2),
      ],
    );
  });
}

class _FakeBoardRepository implements BoardRepository {
  _FakeBoardRepository(this._tasks);

  final List<TaskItem> _tasks;
  final fetchCompleter = Completer<void>();
  final persistCompleter = Completer<void>();

  List<TaskItem>? persistPreviousTasks;
  List<TaskItem>? persistNextTasks;

  @override
  Future<List<TaskItem>> fetchTasks({required DateTimeRangeValue range}) async {
    if (!fetchCompleter.isCompleted) {
      fetchCompleter.complete();
    }
    return _tasks;
  }

  @override
  Future<void> persistBoardChanges({
    required List<TaskItem> previousTasks,
    required List<TaskItem> nextTasks,
    required int movedTaskId,
    required DateTimeRangeValue range,
  }) async {
    persistPreviousTasks = previousTasks;
    persistNextTasks = nextTasks;
    if (!persistCompleter.isCompleted) {
      persistCompleter.complete();
    }
  }
}
