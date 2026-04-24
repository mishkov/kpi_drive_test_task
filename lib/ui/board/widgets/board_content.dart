import 'package:drag_and_drop_lists/drag_and_drop_lists.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../models/board_column.dart';
import 'empty_board_state.dart';
import 'kanban_column.dart';

class BoardContent extends StatelessWidget {
  const BoardContent({
    required this.columns,
    required this.isLoading,
    required this.onMove,
    super.key,
  });

  final List<BoardColumn> columns;
  final bool isLoading;
  final void Function(int oldColumn, int oldItem, int newColumn, int newItem)
  onMove;

  @override
  Widget build(BuildContext context) {
    if (!isLoading && columns.isEmpty) {
      return const EmptyBoardState();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.line),
          ),
          child: DragAndDropLists(
            children: [
              for (final column in columns)
                KanbanColumn(column: column, isLoading: isLoading),
            ],
            onItemReorder: (oldItem, oldList, newItem, newList) {
              onMove(oldList, oldItem, newList, newItem);
            },
            onListReorder: (oldList, newList) {},
            listPadding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            itemDivider: const SizedBox(height: 12),
            listInnerDecoration: const BoxDecoration(color: Colors.transparent),
            listDecoration: BoxDecoration(
              color: AppColors.surfaceMuted.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.line),
            ),
            itemDragHandle: const DragHandle(
              verticalAlignment: DragHandleVerticalAlignment.center,
              child: SizedBox.shrink(),
            ),
            lastItemTargetHeight: 24,
            addLastItemTargetHeightToTop: true,
            axis: Axis.horizontal,
            listWidth: 328,
            listDraggingWidth: 328,
            removeTopPadding: true,
            listGhost: const SizedBox.shrink(),
            itemGhost: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary, width: 1.5),
                color: AppColors.surfaceRaised.withValues(alpha: 0.8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
