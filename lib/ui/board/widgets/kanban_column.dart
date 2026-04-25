import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../models/board_column.dart';
import '../../../models/task_item.dart';
import 'task_card.dart';

class KanbanColumn extends StatefulWidget {
  const KanbanColumn({
    required this.column,
    required this.columnIndex,
    required this.isLoading,
    required this.isSaving,
    required this.onMove,
    super.key,
  });

  final BoardColumn column;
  final int columnIndex;
  final bool isLoading;
  final bool isSaving;
  final void Function(int oldColumn, int oldItem, int newColumn, int newItem)
  onMove;

  @override
  State<KanbanColumn> createState() => _KanbanColumnState();
}

class _KanbanColumnState extends State<KanbanColumn> {
  late List<GlobalKey> _itemKeys;
  int? _hoverIndex;

  @override
  void initState() {
    super.initState();
    _itemKeys = _buildItemKeys();
  }

  @override
  void didUpdateWidget(covariant KanbanColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.column.tasks.length != widget.column.tasks.length) {
      _itemKeys = _buildItemKeys();
    }
  }

  List<GlobalKey> _buildItemKeys() {
    return List<GlobalKey>.generate(
      widget.column.tasks.length,
      (_) => GlobalKey(),
      growable: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isInteractionEnabled = !widget.isLoading && !widget.isSaving;

    return DragTarget<_DragTaskPayload>(
      onWillAcceptWithDetails: (details) {
        if (!isInteractionEnabled) {
          if (_hoverIndex != null) {
            setState(() => _hoverIndex = null);
          }
          return false;
        }

        final nextIndex = _calculateInsertIndex(details.offset);
        final isSameSlot = _isSameSlot(details.data, nextIndex);

        setState(() {
          _hoverIndex = isSameSlot ? null : nextIndex;
        });

        // Keep the current column active for same-column drags as well.
        // Rejecting the first hover can prevent intra-column reordering.
        return true;
      },
      onMove: (details) {
        if (!isInteractionEnabled) {
          return;
        }
        final nextIndex = _calculateInsertIndex(details.offset);
        final nextHoverIndex = _isSameSlot(details.data, nextIndex)
            ? null
            : nextIndex;
        if (_hoverIndex != nextHoverIndex) {
          setState(() => _hoverIndex = nextHoverIndex);
        }
      },
      onLeave: (_) {
        if (_hoverIndex != null) {
          setState(() => _hoverIndex = null);
        }
      },
      onAcceptWithDetails: (details) {
        if (!isInteractionEnabled) {
          setState(() => _hoverIndex = null);
          return;
        }

        final insertIndex =
            _hoverIndex ?? _calculateInsertIndex(details.offset);
        setState(() => _hoverIndex = null);
        if (_isSameSlot(details.data, insertIndex)) {
          return;
        }

        widget.onMove(
          details.data.columnIndex,
          details.data.itemIndex,
          widget.columnIndex,
          insertIndex,
        );
      },
      builder: (context, candidateData, rejectedData) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: candidateData.isNotEmpty
                  ? AppColors.primary
                  : AppColors.line,
            ),
          ),
          child: CustomScrollView(
            slivers: [
              PinnedHeaderSliver(child: _PinnedSummary(column: widget.column)),
              if (widget.isLoading && widget.column.tasks.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ColumnLoader(),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    if (index.isEven) {
                      final insertIndex = index ~/ 2;
                      return _InsertionIndicator(
                        isVisible: _hoverIndex == insertIndex,
                      );
                    }

                    final itemIndex = index ~/ 2;
                    final task = widget.column.tasks[itemIndex];

                    return KeyedSubtree(
                      key: _itemKeys[itemIndex],
                      child: _DraggableTaskCard(
                        task: task,
                        columnIndex: widget.columnIndex,
                        itemIndex: itemIndex,
                        enabled: isInteractionEnabled,
                      ),
                    );
                  }, childCount: widget.column.tasks.length * 2 + 1),
                ),
            ],
          ),
        );
      },
    );
  }

  int _calculateInsertIndex(Offset globalOffset) {
    if (widget.column.tasks.isEmpty) {
      return 0;
    }

    for (var index = 0; index < _itemKeys.length; index++) {
      final context = _itemKeys[index].currentContext;
      if (context == null) {
        continue;
      }

      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox == null || !renderBox.attached || !renderBox.hasSize) {
        continue;
      }

      final topLeft = renderBox.localToGlobal(Offset.zero);
      final midpoint = topLeft.dy + renderBox.size.height / 2;
      if (globalOffset.dy < midpoint) {
        return index;
      }
    }

    return widget.column.tasks.length;
  }

  bool _isSameSlot(_DragTaskPayload payload, int insertIndex) {
    return payload.columnIndex == widget.columnIndex &&
        (payload.itemIndex == insertIndex ||
            payload.itemIndex + 1 == insertIndex);
  }
}

class _PinnedSummary extends StatelessWidget {
  const _PinnedSummary({required this.column});

  final BoardColumn column;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted.withValues(alpha: 0.98),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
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
            const SizedBox(height: 8),
            Chip(label: Text('${column.tasksCount} задач')),
          ],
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
    required this.enabled,
  });

  final TaskItem task;
  final int columnIndex;
  final int itemIndex;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return TaskCard(task: task);
    }

    final payload = _DragTaskPayload(
      task: task,
      columnIndex: columnIndex,
      itemIndex: itemIndex,
    );
    final feedbackWidth = math.min(
      MediaQuery.sizeOf(context).width - 48,
      320.0,
    );

    return Draggable<_DragTaskPayload>(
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

class _InsertionIndicator extends StatelessWidget {
  const _InsertionIndicator({required this.isVisible});

  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      height: isVisible ? 18 : 4,
      decoration: BoxDecoration(
        color: isVisible
            ? AppColors.primary.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: isVisible
            ? Border.all(color: AppColors.primary, width: 1.2)
            : null,
      ),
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
            borderRadius: BorderRadius.circular(8),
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
