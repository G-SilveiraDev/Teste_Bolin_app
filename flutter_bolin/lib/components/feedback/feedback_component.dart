import 'package:flutter/material.dart';

import '../../factory/button_factory.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/feedback_view_model.dart';

class FeedbackComponent extends StatelessWidget {
  final FeedbackViewModel viewModel;

  const FeedbackComponent({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final isLoading = viewModel.type == FeedbackType.loading;
    final color = _getColor();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.large),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: isLoading
                  ? SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: color,
                      ),
                    )
                  : Icon(_getIcon(), size: 32, color: color),
            ),
          ),
          const SizedBox(height: AppSpacing.regular),
          Semantics(
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  viewModel.title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headingSmall,
                ),
                const SizedBox(height: AppSpacing.small),
                Text(
                  viewModel.message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.subtitle,
                ),
              ],
            ),
          ),
          // Loading never offers retry; without a callback the action is hidden.
          if (!isLoading && viewModel.onRetry != null) ...[
            const SizedBox(height: AppSpacing.large),
            ButtonFactory.primary(
              text: viewModel.actionText,
              onPressed: viewModel.onRetry,
            ),
          ],
        ],
      ),
    );
  }

  Color _getColor() {
    switch (viewModel.type) {
      case FeedbackType.noConnection:
      case FeedbackType.timeout:
        return AppColors.warning;
      case FeedbackType.serviceError:
        return AppColors.error;
      case FeedbackType.loading:
        return AppColors.primary;
    }
  }

  IconData _getIcon() {
    switch (viewModel.type) {
      case FeedbackType.noConnection:
        return Icons.wifi_off_rounded;
      case FeedbackType.serviceError:
        return Icons.cloud_off_rounded;
      case FeedbackType.timeout:
        return Icons.timer_off_outlined;
      case FeedbackType.loading:
        return Icons.hourglass_empty;
    }
  }
}
