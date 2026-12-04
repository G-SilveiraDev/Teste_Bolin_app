import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/input_view_model.dart';

class InputComponent extends StatefulWidget {
  final InputViewModel viewModel;

  const InputComponent({
    super.key,
    required this.viewModel,
  });

  @override
  State<InputComponent> createState() => _InputComponentState();
}

class _InputComponentState extends State<InputComponent> {
  bool _obscured = true;

  InputViewModel get viewModel => widget.viewModel;

  @override
  Widget build(BuildContext context) {
    final field = viewModel.type == InputType.dateTime
        ? _buildPickerField()
        : _buildTextField();

    if (!viewModel.labelAbove) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          viewModel.label,
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: AppSpacing.small),
        field,
      ],
    );
  }

  Widget _buildTextField() {
    final isPassword = viewModel.type == InputType.password;

    return TextFormField(
      controller: viewModel.controller,
      initialValue:
          viewModel.controller == null ? viewModel.initialValue : null,
      enabled: viewModel.isEnabled,
      keyboardType: _getKeyboardType(),
      obscureText: isPassword && _obscured,
      maxLines: isPassword ? 1 : viewModel.maxLines,
      onChanged: viewModel.onChanged,
      validator: viewModel.validator,
      style: AppTextStyles.bodyMedium,
      decoration: InputDecoration(
        labelText: viewModel.labelAbove ? null : viewModel.label,
        hintText: viewModel.hint,
        errorText: viewModel.errorText,
        prefixIcon: viewModel.prefixIcon != null
            ? Icon(
                viewModel.prefixIcon,
                color: AppColors.textSecondary,
              )
            : null,
        suffixIcon: isPassword
            ? IconButton(
                tooltip: _obscured ? 'Mostrar senha' : 'Ocultar senha',
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(
                  _obscured
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              )
            : null,
        contentPadding: const EdgeInsets.all(
          AppSpacing.inputPadding,
        ),
      ),
    );
  }

  Widget _buildPickerField() {
    final hasValue = viewModel.displayValue != null;

    return InkWell(
      onTap: viewModel.isEnabled ? viewModel.onTap : null,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: InputDecorator(
        isEmpty: !hasValue,
        decoration: InputDecoration(
          enabled: viewModel.isEnabled,
          labelText: viewModel.labelAbove ? null : viewModel.label,
          hintText: viewModel.hint,
          errorText: viewModel.errorText,
          prefixIcon: viewModel.prefixIcon != null
              ? Icon(
                  viewModel.prefixIcon,
                  color: AppColors.textSecondary,
                )
              : null,
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            color: AppColors.textSecondary,
            size: 18,
          ),
          contentPadding: const EdgeInsets.all(
            AppSpacing.inputPadding,
          ),
        ),
        child: Text(
          viewModel.displayValue ?? '',
          style: AppTextStyles.bodyMedium,
        ),
      ),
    );
  }

  TextInputType _getKeyboardType() {
    switch (viewModel.type) {
      case InputType.text:
        return TextInputType.text;

      case InputType.email:
        return TextInputType.emailAddress;

      case InputType.password:
        return TextInputType.visiblePassword;

      case InputType.number:
        return const TextInputType.numberWithOptions(
          decimal: true,
        );

      case InputType.multiline:
        return TextInputType.multiline;

      case InputType.dateTime:
        return TextInputType.datetime;
    }
  }
}
