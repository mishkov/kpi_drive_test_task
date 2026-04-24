import 'package:flutter/material.dart';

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

    return ListView(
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
              onMove: onMove,
            ),
          ),
          if (columnIndex < columns.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
