import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../models/board_column.dart';
import '../../../models/task_item.dart';
import 'task_card.dart';

class KanbanColumn extends StatelessWidget {
  const KanbanColumn({
    required this.column,
    required this.columnIndex,
    required this.isLoading,
    required this.onMove,
    super.key,
  });

  final BoardColumn column;
  final int columnIndex;
  final bool isLoading;
  final void Function(int oldColumn, int oldItem, int newColumn, int newItem)
  onMove;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: CustomScrollView(
        slivers: [
          PinnedHeaderSliver(child: _PinnedSummary(column: column)),
          if (isLoading && column.tasks.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: _ColumnLoader(),
            )
          else
            SliverList(
              delegate: SliverChildListDelegate.fixed([
                _DropTarget(
                  oldColumnIndex: columnIndex,
                  newColumnIndex: columnIndex,
                  newItemIndex: 0,
                  onMove: onMove,
                ),
                for (
                  var itemIndex = 0;
                  itemIndex < column.tasks.length;
                  itemIndex++
                ) ...[
                  _DraggableTaskCard(
                    task: column.tasks[itemIndex],
                    columnIndex: columnIndex,
                    itemIndex: itemIndex,
                  ),
                  _DropTarget(
                    oldColumnIndex: columnIndex,
                    newColumnIndex: columnIndex,
                    newItemIndex: itemIndex + 1,
                    onMove: onMove,
                  ),
                ],
              ]),
            ),
        ],
      ),
    );
  }
}

class _PinnedSummary extends StatelessWidget {
  const _PinnedSummary({required this.column});

  final BoardColumn column;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceMuted.withValues(alpha: 0.98),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.98),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lineBright),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      column.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.text,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Chip(label: Text('${column.tasksCount} задач')),
            ],
          ),
        ),
      ),
    );
  }
}

class _DraggableTaskCard extends StatelessWidget {
  const _DraggableTaskCard({
    required this.task,
    required this.columnIndex,
    required this.itemIndex,
  });

  final TaskItem task;
  final int columnIndex;
  final int itemIndex;

  @override
  Widget build(BuildContext context) {
    final payload = _DragTaskPayload(
      task: task,
      columnIndex: columnIndex,
      itemIndex: itemIndex,
    );
    final feedbackWidth = math.min(
      MediaQuery.sizeOf(context).width - 48,
      320.0,
    );

    return LongPressDraggable<_DragTaskPayload>(
      data: payload,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: feedbackWidth,
          child: TaskCard(task: task),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.28, child: TaskCard(task: task)),
      child: TaskCard(task: task),
    );
  }
}

class _DropTarget extends StatefulWidget {
  const _DropTarget({
    required this.oldColumnIndex,
    required this.newColumnIndex,
    required this.newItemIndex,
    required this.onMove,
  });

  final int oldColumnIndex;
  final int newColumnIndex;
  final int newItemIndex;
  final void Function(int oldColumn, int oldItem, int newColumn, int newItem)
  onMove;

  @override
  State<_DropTarget> createState() => _DropTargetState();
}

class _DropTargetState extends State<_DropTarget> {
  bool _isActive = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<_DragTaskPayload>(
      onWillAcceptWithDetails: (details) {
        final payload = details.data;
        final isSameColumn = payload.columnIndex == widget.newColumnIndex;
        final isSameSlot =
            isSameColumn &&
            (payload.itemIndex == widget.newItemIndex ||
                payload.itemIndex + 1 == widget.newItemIndex);

        final canAccept = !isSameSlot;
        setState(() => _isActive = canAccept);
        return canAccept;
      },
      onLeave: (_) {
        if (_isActive) {
          setState(() => _isActive = false);
        }
      },
      onAcceptWithDetails: (details) {
        setState(() => _isActive = false);
        widget.onMove(
          details.data.columnIndex,
          details.data.itemIndex,
          widget.newColumnIndex,
          widget.newItemIndex,
        );
      },
      builder: (context, candidateData, rejectedData) {
        final visible = _isActive || candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          height: visible ? 18 : 6,
          decoration: BoxDecoration(
            color: visible
                ? AppColors.primary.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: visible
                ? Border.all(color: AppColors.primary, width: 1.2)
                : null,
          ),
        );
      },
    );
  }
}

class _ColumnLoader extends StatelessWidget {
  const _ColumnLoader();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}

class _DragTaskPayload {
  const _DragTaskPayload({
    required this.task,
    required this.columnIndex,
    required this.itemIndex,
  });

  final TaskItem task;
  final int columnIndex;
  final int itemIndex;
}
