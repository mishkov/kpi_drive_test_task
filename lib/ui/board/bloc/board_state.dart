part of 'board_bloc.dart';

class BoardState extends Equatable {
  const BoardState({
    required this.status,
    required this.range,
    required this.columns,
    required this.allTasks,
    required this.message,
    required this.isSaving,
  });

  factory BoardState.initial() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month);
    final end = DateTime(now.year, now.month + 1, 0);

    return BoardState(
      status: BoardStatus.initial,
      range: DateTimeRange(start: start, end: end),
      columns: const [],
      allTasks: const [],
      message: null,
      isSaving: false,
    );
  }

  final BoardStatus status;
  final DateTimeRange range;
  final List<BoardColumn> columns;
  final List<TaskItem> allTasks;
  final String? message;
  final bool isSaving;

  bool get isLoading => status == BoardStatus.loading;

  bool get hasData => columns.isNotEmpty;

  BoardState copyWith({
    BoardStatus? status,
    DateTimeRange? range,
    List<BoardColumn>? columns,
    List<TaskItem>? allTasks,
    String? message,
    bool clearMessage = false,
    bool? isSaving,
  }) {
    return BoardState(
      status: status ?? this.status,
      range: range ?? this.range,
      columns: columns ?? this.columns,
      allTasks: allTasks ?? this.allTasks,
      message: clearMessage ? null : message ?? this.message,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
    status,
    range,
    columns,
    allTasks,
    message,
    isSaving,
  ];
}

enum BoardStatus { initial, loading, success, failure }
