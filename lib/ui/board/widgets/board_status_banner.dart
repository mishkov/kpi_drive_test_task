import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

class BoardStatusBanner extends StatelessWidget {
  const BoardStatusBanner({
    required this.isLoading,
    required this.isSaving,
    required this.hasData,
    required this.errorMessage,
    super.key,
  });

  final bool isLoading;
  final bool isSaving;
  final bool hasData;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final hasError = errorMessage != null && errorMessage!.isNotEmpty;
    final message = hasError
        ? errorMessage!
        : isSaving
        ? 'Сохраняем новое положение карточек...'
        : isLoading
        ? 'Загружаем задачи из KPI Drive...'
        : hasData
        ? 'Задачи сгруппированы по папкам. Перетаскивайте карточки между столбцами и меняйте порядок без лишних кликов. Порядок внутри столбца тоже сохраняется.'
        : 'Выберите период и загрузите задачи.';

    final icon = hasError
        ? Icons.error_outline_rounded
        : isSaving
        ? Icons.cloud_upload_outlined
        : isLoading
        ? Icons.downloading_rounded
        : Icons.touch_app_outlined;
    final iconColor = hasError
        ? AppColors.danger
        : isSaving
        ? AppColors.primary
        : isLoading
        ? AppColors.primary
        : AppColors.secondary;
    final borderColor = hasError ? AppColors.danger : AppColors.line;
    final backgroundColor = hasError
        ? const Color(0xFF22100F)
        : AppColors.surfaceRaised.withValues(alpha: 0.88);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
