import 'package:equatable/equatable.dart';

import 'task_item.dart';

class BoardColumn extends Equatable {
  const BoardColumn({
    required this.id,
    required this.title,
    required this.tasks,
  });

  final int id;
  final String title;
  final List<TaskItem> tasks;

  int get tasksCount => tasks.length;

  @override
  List<Object?> get props => [id, title, tasks];
}
