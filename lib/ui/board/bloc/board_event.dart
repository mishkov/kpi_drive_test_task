part of 'board_bloc.dart';

sealed class BoardEvent {
  const BoardEvent();
}

class BoardRequested extends BoardEvent {
  const BoardRequested();
}

class BoardDateRangeChanged extends BoardEvent {
  const BoardDateRangeChanged(this.range);

  final DateTimeRange range;
}

class BoardTaskMoved extends BoardEvent {
  const BoardTaskMoved({
    required this.oldColumnIndex,
    required this.oldItemIndex,
    required this.newColumnIndex,
    required this.newItemIndex,
  });

  final int oldColumnIndex;
  final int oldItemIndex;
  final int newColumnIndex;
  final int newItemIndex;
}

class BoardMessageShown extends BoardEvent {
  const BoardMessageShown();
}
