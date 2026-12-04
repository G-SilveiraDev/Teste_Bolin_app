
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/button_view_model.dart';

class ButtonComponent extends StatelessWidget {
  final ButtonViewModel viewModel;

  const ButtonComponent({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled =
        viewModel.isEnabled &&
        !viewModel.isLoading &&
        viewModel.onPressed != null;

    final Color foregroundColor = _getForegroundColor();

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (viewModel.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                foregroundColor,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.small),
        ] else if (viewModel.icon != null) ...[
          Icon(viewModel.icon, size: 18, color: foregroundColor),
          const SizedBox(width: AppSpacing.small),
        ],
        Text(
          viewModel.text,
          style: _getTextStyle(),
        ),
      ],
    );

    switch (viewModel.type) {
      case ButtonType.primary:
        return ElevatedButton(
          onPressed: enabled ? viewModel.onPressed : null,
          style: _elevatedStyle(
            background: AppColors.primary,
            foreground: AppColors.background,
          ),
          child: content,
        );

      case ButtonType.secondary:
        return ElevatedButton(
          onPressed: enabled ? viewModel.onPressed : null,
          style: _elevatedStyle(
            background: AppColors.surfaceSecondary,
            foreground: AppColors.textPrimary,
          ),
          child: content,
        );

      case ButtonType.outlined:
        return OutlinedButton(
          onPressed: enabled ? viewModel.onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(
              color: AppColors.primary,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.large,
              vertical: AppSpacing.regular,
            ),
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppSpacing.radiusMedium,
              ),
            ),
          ),
          child: content,
        );

      case ButtonType.text:
        return TextButton(
          onPressed: enabled ? viewModel.onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.regular,
              vertical: AppSpacing.small,
            ),
          ),
          child: content,
        );
    }
  }

  ButtonStyle _elevatedStyle({
    required Color background,
    required Color foreground,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.large,
        vertical: AppSpacing.regular,
      ),
      minimumSize: const Size(0, 48),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          AppSpacing.radiusMedium,
        ),
      ),
    );
  }

  Color _getForegroundColor() {
    switch (viewModel.type) {
      case ButtonType.primary:
        return AppColors.background;

      case ButtonType.secondary:
        return AppColors.textPrimary;

      case ButtonType.outlined:
      case ButtonType.text:
        return AppColors.primary;
    }
  }

  TextStyle _getTextStyle() {
  switch (viewModel.type) {
    case ButtonType.primary:
      return AppTextStyles.button;

    case ButtonType.secondary:
      return AppTextStyles.button.copyWith(
        color: AppColors.textPrimary,
      );

    case ButtonType.outlined:
    case ButtonType.text:
      return AppTextStyles.button.copyWith(
        color: AppColors.primary,
      );
  }
}
}
