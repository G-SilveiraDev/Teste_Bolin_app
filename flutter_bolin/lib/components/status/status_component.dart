
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/status_view_model.dart';

class StatusComponent extends StatelessWidget {
  final StatusViewModel viewModel;

  const StatusComponent({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = _getStatusColor();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.small,
      ),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(
          AppSpacing.radiusCircular,
        ),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        viewModel.text,
        style: AppTextStyles.bodySmall.copyWith(
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (viewModel.type) {
      case StatusType.active:
        return AppColors.success;

      case StatusType.pending:
        return AppColors.warning;

      case StatusType.finished:
        return AppColors.textSecondary;

      case StatusType.cancelled:
        return AppColors.error;
    }
  }
}
