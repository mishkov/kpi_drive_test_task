import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../models/task_item.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({required this.task, super.key});

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            task.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.text,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}
