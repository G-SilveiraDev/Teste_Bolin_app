
import 'package:flutter/material.dart';

//import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/card_view_model.dart';

class CardComponent extends StatelessWidget {
  final CardViewModel viewModel;

  const CardComponent({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: viewModel.onTap,
        borderRadius: BorderRadius.circular(
          AppSpacing.radiusLarge,
        ),
        child: Padding(
          padding: viewModel.padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (viewModel.title != null ||
                  viewModel.subtitle != null ||
                  viewModel.leading != null ||
                  viewModel.trailing != null)
                Row(
                  children: [
                    if (viewModel.leading != null) ...[
                      viewModel.leading!,
                      const SizedBox(
                        width: AppSpacing.medium,
                      ),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          if (viewModel.title != null)
                            Text(
                              viewModel.title!,
                              style: AppTextStyles.title,
                            ),
                          if (viewModel.subtitle != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xSmall,
                              ),
                              child: Text(
                                viewModel.subtitle!,
                                style: AppTextStyles.subtitle,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (viewModel.trailing != null)
                      viewModel.trailing!,
                  ],
                ),
              if (viewModel.content != null) ...[
                if (viewModel.title != null ||
                    viewModel.subtitle != null ||
                    viewModel.leading != null ||
                    viewModel.trailing != null)
                  const SizedBox(
                    height: AppSpacing.medium,
                  ),
                viewModel.content!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
