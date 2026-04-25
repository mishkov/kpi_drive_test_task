import 'package:equatable/equatable.dart';

class TaskItem extends Equatable {
  const TaskItem({
    required this.id,
    required this.historyId,
    required this.parentId,
    required this.parentName,
    required this.name,
    required this.order,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    final parentId = json['parent_id'] as int;
    final parentName = (json['parent_name'] as String?)?.trim();

    return TaskItem(
      id: json['indicator_to_mo_id'] as int,
      historyId: json['indicator_to_mo_hst_id'] as int?,
      parentId: parentId,
      parentName: parentName == null || parentName.isEmpty
          ? 'Безымянная папка (#$parentId)'
          : parentName,
      name: json['name'] as String? ?? 'Без названия',
      order: json['order'] as int? ?? 0,
    );
  }

  final int id;
  final int? historyId;
  final int parentId;
  final String parentName;
  final String name;
  final int order;

  TaskItem copyWith({
    int? historyId,
    int? parentId,
    String? parentName,
    String? name,
    int? order,
  }) {
    return TaskItem(
      id: id,
      historyId: historyId ?? this.historyId,
      parentId: parentId ?? this.parentId,
      parentName: parentName ?? this.parentName,
      name: name ?? this.name,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [id, historyId, parentId, parentName, name, order];
}
