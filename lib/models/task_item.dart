import 'package:equatable/equatable.dart';

class TaskItem extends Equatable {
  const TaskItem({
    required this.id,
    required this.historyId,
    required this.parentId,
    required this.name,
    required this.order,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['indicator_to_mo_id'] as int,
      historyId: json['indicator_to_mo_hst_id'] as int?,
      parentId: json['parent_id'] as int,
      name: json['name'] as String? ?? 'Без названия',
      order: json['order'] as int? ?? 0,
    );
  }

  final int id;
  final int? historyId;
  final int parentId;
  final String name;
  final int order;

  TaskItem copyWith({int? historyId, int? parentId, String? name, int? order}) {
    return TaskItem(
      id: id,
      historyId: historyId ?? this.historyId,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [id, historyId, parentId, name, order];
}
