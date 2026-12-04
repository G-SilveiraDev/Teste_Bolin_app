import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/avatar_view_model.dart';

class AvatarComponent extends StatelessWidget {
  final AvatarViewModel viewModel;

  const AvatarComponent({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final size = viewModel.size;

    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceSecondary,
        border: Border.all(
          color: viewModel.highlighted ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Text(
        viewModel.initials,
        style: AppTextStyles.bodySmall.copyWith(
          fontSize: size * 0.32,
          fontWeight: FontWeight.w600,
          color: viewModel.highlighted
              ? AppColors.primary
              : AppColors.textPrimary,
        ),
      ),
    );

    if (viewModel.onTap == null) return avatar;

    return Material(
      color: AppColors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: viewModel.onTap,
        child: avatar,
      ),
    );
  }
}
