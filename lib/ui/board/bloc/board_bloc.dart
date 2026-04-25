import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_exception.dart';
import '../../../data/board_api_client.dart';
import '../../../models/board_column.dart';
import '../../../models/task_item.dart';
import '../../../repositories/board_repository.dart';

part 'board_event.dart';
part 'board_state.dart';

class BoardBloc extends Bloc<BoardEvent, BoardState> {
  BoardBloc({required BoardRepository repository})
    : _repository = repository,
      super(BoardState.initial()) {
    on<BoardRequested>(_onRequested);
    on<BoardDateRangeChanged>(_onDateRangeChanged);
    on<BoardTaskMoved>(_onTaskMoved);
    on<BoardMessageShown>(_onMessageShown);
  }

  final BoardRepository _repository;

  Future<void> _onRequested(
    BoardRequested event,
    Emitter<BoardState> emit,
  ) async {
    emit(state.copyWith(status: BoardStatus.loading, clearMessage: true));

    try {
      final tasks = await _repository.fetchTasks(
        range: _rangeValue(state.range),
      );
      emit(
        state.copyWith(
          status: BoardStatus.success,
          columns: _buildColumns(tasks),
          allTasks: tasks,
          clearMessage: true,
          isSaving: false,
        ),
      );
    } catch (error) {
      _logBoardError('Failed to load board', error);
      emit(
        state.copyWith(
          status: BoardStatus.failure,
          message: _humanizeError(error),
          isSaving: false,
        ),
      );
    }
  }

  Future<void> _onDateRangeChanged(
    BoardDateRangeChanged event,
    Emitter<BoardState> emit,
  ) async {
    emit(
      state.copyWith(
        range: event.range,
        status: BoardStatus.loading,
        clearMessage: true,
      ),
    );

    add(const BoardRequested());
  }

  Future<void> _onTaskMoved(
    BoardTaskMoved event,
    Emitter<BoardState> emit,
  ) async {
    if (state.isSaving || state.columns.isEmpty) {
      return;
    }

    final range = _rangeValue(state.range);
    final previousTasks = state.allTasks;
    final nextTasks = _moveTask(
      columns: state.columns,
      oldColumnIndex: event.oldColumnIndex,
      oldItemIndex: event.oldItemIndex,
      newColumnIndex: event.newColumnIndex,
      newItemIndex: event.newItemIndex,
    );

    if (nextTasks == null) {
      return;
    }

    final movedTaskId =
        state.columns[event.oldColumnIndex].tasks[event.oldItemIndex].id;
    if (!nextTasks.any((task) => task.id == movedTaskId)) {
      return;
    }

    emit(
      state.copyWith(
        columns: _buildColumns(nextTasks),
        allTasks: nextTasks,
        isSaving: true,
        clearMessage: true,
      ),
    );

    try {
      await _repository.persistBoardChanges(
        previousTasks: previousTasks,
        nextTasks: nextTasks,
        movedTaskId: movedTaskId,
        range: range,
      );

      emit(state.copyWith(isSaving: false, message: 'Изменения сохранены.'));
    } catch (error) {
      _logBoardError('Failed to persist board changes', error);
      final errorMessage = _humanizeError(error);

      try {
        final syncedTasks = await _repository.fetchTasks(range: range);
        emit(
          state.copyWith(
            status: BoardStatus.success,
            columns: _buildColumns(syncedTasks),
            allTasks: syncedTasks,
            isSaving: false,
            message:
                'Не удалось сохранить изменения:\n$errorMessage\n\nДоска обновлена с сервера.',
          ),
        );
      } catch (reloadError) {
        _logBoardError('Failed to reload board after save error', reloadError);
        emit(
          state.copyWith(
            status: BoardStatus.success,
            columns: _buildColumns(previousTasks),
            allTasks: previousTasks,
            isSaving: false,
            message: 'Не удалось сохранить изменения:\n$errorMessage',
          ),
        );
      }
    }
  }

  void _onMessageShown(BoardMessageShown event, Emitter<BoardState> emit) {
    emit(state.copyWith(clearMessage: true));
  }

  DateTimeRangeValue _rangeValue(DateTimeRange range) {
    return DateTimeRangeValue(start: range.start, end: range.end);
  }

  List<BoardColumn> _buildColumns(List<TaskItem> tasks) {
    final sortedTasks = [...tasks]
      ..sort((a, b) {
        final parentCompare = a.parentId.compareTo(b.parentId);
        if (parentCompare != 0) {
          return parentCompare;
        }

        final orderCompare = a.order.compareTo(b.order);
        if (orderCompare != 0) {
          return orderCompare;
        }

        return a.id.compareTo(b.id);
      });

    return sortedTasks
        .groupListsBy((task) => task.parentId)
        .entries
        .map(
          (entry) => BoardColumn(
            id: entry.key,
            title: entry.value.first.parentName,
            tasks: entry.value,
          ),
        )
        .sorted((a, b) {
          final countCompare = b.tasksCount.compareTo(a.tasksCount);
          if (countCompare != 0) {
            return countCompare;
          }

          return a.title.compareTo(b.title);
        });
  }

  static List<TaskItem>? _moveTask({
    required List<BoardColumn> columns,
    required int oldColumnIndex,
    required int oldItemIndex,
    required int newColumnIndex,
    required int newItemIndex,
  }) {
    if (oldColumnIndex < 0 || oldColumnIndex >= columns.length) {
      return null;
    }

    if (newColumnIndex < 0 || newColumnIndex >= columns.length) {
      return null;
    }

    final mutableColumns = columns
        .map((column) => List<TaskItem>.of(column.tasks))
        .toList(growable: false);

    final sourceItems = mutableColumns[oldColumnIndex];
    if (oldItemIndex < 0 || oldItemIndex >= sourceItems.length) {
      return null;
    }

    final destinationItems = mutableColumns[newColumnIndex];
    final destinationColumn = columns[newColumnIndex];

    final removedTask = sourceItems.removeAt(oldItemIndex);
    final adjustedTask = removedTask.copyWith(
      parentId: destinationColumn.id,
      parentName: destinationColumn.title,
    );

    var insertIndex = newItemIndex;
    if (oldColumnIndex == newColumnIndex && oldItemIndex < newItemIndex) {
      insertIndex -= 1;
    }

    insertIndex = insertIndex.clamp(0, destinationItems.length);
    destinationItems.insert(insertIndex, adjustedTask);

    final rebuilt = <TaskItem>[];
    for (var columnIndex = 0; columnIndex < columns.length; columnIndex++) {
      final columnId = columns[columnIndex].id;
      final items = mutableColumns[columnIndex];
      for (var itemIndex = 0; itemIndex < items.length; itemIndex++) {
        rebuilt.add(
          items[itemIndex].copyWith(
            parentId: columnId,
            parentName: columns[columnIndex].title,
            order: itemIndex + 1,
          ),
        );
      }
    }
    return rebuilt;
  }

  String _humanizeError(Object error) {
    if (error is ApiException) {
      return error.displayMessage;
    }

    return error.toString();
  }

  void _logBoardError(String message, Object error) {
    if (error is ApiException) {
      AppLogger.error(message, error: error, data: error.diagnostics);
      return;
    }

    AppLogger.error(message, error: error);
  }
}
