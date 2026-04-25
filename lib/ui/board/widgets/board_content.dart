import 'package:flutter/material.dart';

import '../../../models/board_column.dart';
import 'empty_board_state.dart';
import 'kanban_column.dart';

class BoardContent extends StatelessWidget {
  const BoardContent({
    required this.columns,
    required this.isLoading,
    required this.isSaving,
    required this.onMove,
    super.key,
  });

  final List<BoardColumn> columns;
  final bool isLoading;
  final bool isSaving;
  final void Function(int oldColumn, int oldItem, int newColumn, int newItem)
  onMove;

  @override
  Widget build(BuildContext context) {
    if (!isLoading && columns.isEmpty) {
      return const EmptyBoardState();
    }

    return Stack(
      children: [
        IgnorePointer(
          ignoring: isLoading || isSaving,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            children: [
              for (
                var columnIndex = 0;
                columnIndex < columns.length;
                columnIndex++
              ) ...[
                SizedBox(
                  width: 328,
                  child: KanbanColumn(
                    column: columns[columnIndex],
                    columnIndex: columnIndex,
                    isLoading: isLoading,
                    isSaving: isSaving,
                    onMove: onMove,
                  ),
                ),
                if (columnIndex < columns.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (isLoading || isSaving)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey.withValues(alpha: 0.5),
                ),
                alignment: Alignment.center,
                child: CircularProgressIndicator.adaptive(),
              ),
            ),
          ),
      ],
    );
  }
}
