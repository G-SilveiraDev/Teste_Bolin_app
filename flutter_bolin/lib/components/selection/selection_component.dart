
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/selection_view_model.dart';

class SelectionComponent extends StatelessWidget {
  final SelectionViewModel viewModel;

  const SelectionComponent({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = viewModel.isSelected;
    final isEnabled = viewModel.isEnabled;

    final borderColor = !isEnabled
        ? AppColors.border
        : isSelected
            ? AppColors.primary
            : AppColors.border;

    final backgroundColor = isSelected
        ? AppColors.surfaceSecondary
        : AppColors.surface;

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(
          AppSpacing.radiusMedium,
        ),
        child: InkWell(
          onTap: isEnabled ? viewModel.onTap : null,
          borderRadius: BorderRadius.circular(
            AppSpacing.radiusMedium,
          ),
          child: Container(
            padding: const EdgeInsets.all(
              AppSpacing.regular,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                AppSpacing.radiusMedium,
              ),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                if (viewModel.leading != null) ...[
                  viewModel.leading!,
                  const SizedBox(
                    width: AppSpacing.medium,
                  ),
                ] else if (viewModel.icon != null) ...[
                  Icon(
                    viewModel.icon,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(
                    width: AppSpacing.medium,
                  ),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        viewModel.title,
                        style: AppTextStyles.title,
                      ),
                      if (viewModel.subtitle != null) ...[
                        const SizedBox(
                          height: AppSpacing.xSmall,
                        ),
                        Text(
                          viewModel.subtitle!,
                          style: AppTextStyles.subtitle,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(
                  width: AppSpacing.medium,
                ),
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
