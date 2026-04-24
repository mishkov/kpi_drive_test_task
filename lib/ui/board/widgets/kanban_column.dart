import 'package:drag_and_drop_lists/drag_and_drop_lists.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../models/board_column.dart';
import 'task_card.dart';

class KanbanColumn extends DragAndDropList {
  KanbanColumn({
    required BoardColumn column,
    required bool isLoading,
    super.key,
  }) : super(
         canDrag: false,
         header: _ColumnHeader(column: column),
         children: [
           if (isLoading && column.tasks.isEmpty)
             DragAndDropItem(child: const _ColumnLoader())
           else
             for (final task in column.tasks)
               DragAndDropItem(child: TaskCard(task: task)),
         ],
       );
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({required this.column});

  final BoardColumn column;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                height: 10,
                width: 10,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.55),
                      blurRadius: 14,
                    ),
                  ],
                ),
              ),
              Text(
                column.title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: AppColors.text),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Chip(label: Text('${column.tasksCount} задач')),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PID ${column.parentId}',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ColumnLoader extends StatelessWidget {
  const _ColumnLoader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
