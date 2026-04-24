import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../bloc/board_bloc.dart';
import '../widgets/board_view.dart';

class BoardPage extends StatelessWidget {
  const BoardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<BoardBloc, BoardState>(
      listenWhen: (previous, current) => previous.message != current.message,
      listener: (context, state) {
        final message = state.message;
        if (message == null || message.isEmpty) {
          return;
        }

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));

        context.read<BoardBloc>().add(const BoardMessageShown());
      },
      child: BlocBuilder<BoardBloc, BoardState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: AppColors.surface,
              elevation: 0,
              scrolledUnderElevation: 0,
              titleSpacing: 20,
              title: Text(
                'KPI Drive Kanban Test Task',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              actions: [
                _AppBarButton(
                  icon: Icons.event_outlined,
                  label: _formatRange(state.range),
                  onPressed: () => _pickDateRange(context, state.range),
                ),
                const SizedBox(width: 8),
                _AppBarButton(
                  icon: Icons.sync_rounded,
                  label: 'Обновить',
                  onPressed: () =>
                      context.read<BoardBloc>().add(const BoardRequested()),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Помощь',
                  onPressed: () => _showHelpDialog(context),
                  icon: const Icon(Icons.help_outline_rounded),
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
              ],
            ),
            body: SafeArea(
              top: false,
              child: BoardView(
                onMove: (oldColumn, oldItem, newColumn, newItem) {
                  context.read<BoardBloc>().add(
                    BoardTaskMoved(
                      oldColumnIndex: oldColumn,
                      oldItemIndex: oldItem,
                      newColumnIndex: newColumn,
                      newItemIndex: newItem,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    DateTimeRange initialRange,
  ) async {
    final nextRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030, 12, 31),
      initialDateRange: initialRange,
      saveText: 'Применить',
      helpText: 'Выберите период задач',
      confirmText: 'Применить',
      cancelText: 'Отмена',
    );

    if (nextRange == null || !context.mounted) {
      return;
    }

    context.read<BoardBloc>().add(BoardDateRangeChanged(nextRange));
  }

  Future<void> _showHelpDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceRaised,
          title: const Text('Помощь'),
          content: const Text(
            'При нажатии этой кнопки могла бы открываться документация',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Закрыть'),
            ),
          ],
        );
      },
    );
  }

  static String _formatRange(DateTimeRange range) {
    final formatter = DateFormat('dd.MM.yyyy');
    return '${formatter.format(range.start)} - ${formatter.format(range.end)}';
  }
}

class _AppBarButton extends StatelessWidget {
  const _AppBarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: AppColors.surfaceRaised,
          foregroundColor: AppColors.text,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.lineBright),
          ),
        ),
        icon: Icon(icon, size: 18, color: AppColors.primary),
        label: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
