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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columnHeight = constraints.maxHeight.isFinite
                  ? constraints.maxHeight - 24
                  : 640.0;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (
                      var columnIndex = 0;
                      columnIndex < columns.length;
                      columnIndex++
                    ) ...[
                      SizedBox(
                        width: 328,
                        height: columnHeight,
                        child: KanbanColumn(
                          column: columns[columnIndex],
                          columnIndex: columnIndex,
                          isLoading: isLoading,
                          onMove: onMove,
                        ),
                      ),
                      if (columnIndex < columns.length - 1)
                        const SizedBox(width: 12),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
