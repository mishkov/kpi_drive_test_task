import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme/app_colors.dart';
import '../bloc/board_bloc.dart';
import 'board_content.dart';
import 'board_status_banner.dart';

class BoardView extends StatelessWidget {
  const BoardView({required this.onMove, super.key});

  final void Function(int oldColumn, int oldItem, int newColumn, int newItem)
  onMove;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BoardBloc, BoardState>(
      builder: (context, state) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                AppColors.background,
                AppColors.backgroundAccent,
                Color(0xFF080808),
              ],
              stops: const [0, 0.6, 1],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              BoardStatusBanner(
                isLoading: state.isLoading,
                isSaving: state.isSaving,
                hasData: state.hasData,
                errorMessage: state.status == BoardStatus.failure
                    ? state.message
                    : null,
              ),
              Expanded(
                child: BoardContent(
                  columns: state.columns,
                  isLoading: state.isLoading,
                  onMove: onMove,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
