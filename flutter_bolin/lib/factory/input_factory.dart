import 'package:flutter/material.dart';

import '../components/inputs/input_component.dart';
import '../view_model/input_view_model.dart';

class InputFactory {
  static InputComponent create({
    required String label,
    String? hint,
    InputType type = InputType.text,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    bool isEnabled = true,
    int maxLines = 1,
    IconData? prefixIcon,
    bool labelAbove = false,
    String? errorText,
    String? initialValue,
    String? displayValue,
    VoidCallback? onTap,
    Key? key,
  }) {
    return InputComponent(
      key: key,
      viewModel: InputViewModel(
        label: label,
        hint: hint,
        type: type,
        controller: controller,
        onChanged: onChanged,
        validator: validator,
        isEnabled: isEnabled,
        maxLines: maxLines,
        prefixIcon: prefixIcon,
        labelAbove: labelAbove,
        errorText: errorText,
        initialValue: initialValue,
        displayValue: displayValue,
        onTap: onTap,
      ),
    );
  }

  static InputComponent text({
    required String label,
    String? hint,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    bool labelAbove = false,
    String? errorText,
    String? initialValue,
    bool isEnabled = true,
  }) {
    return create(
      label: label,
      hint: hint,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      type: InputType.text,
      labelAbove: labelAbove,
      errorText: errorText,
      initialValue: initialValue,
      isEnabled: isEnabled,
    );
  }

  static InputComponent email({
    required String label,
    String? hint,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    bool labelAbove = false,
    String? errorText,
    bool isEnabled = true,
  }) {
    return create(
      label: label,
      hint: hint,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      type: InputType.email,
      labelAbove: labelAbove,
      errorText: errorText,
      isEnabled: isEnabled,
    );
  }

  static InputComponent password({
    required String label,
    String? hint,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    bool labelAbove = false,
    String? errorText,
    bool isEnabled = true,
  }) {
    return create(
      label: label,
      hint: hint,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      type: InputType.password,
      labelAbove: labelAbove,
      errorText: errorText,
      isEnabled: isEnabled,
    );
  }

  static InputComponent number({
    required String label,
    String? hint,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    bool labelAbove = false,
    String? errorText,
    String? initialValue,
    bool isEnabled = true,
  }) {
    return create(
      label: label,
      hint: hint,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      type: InputType.number,
      labelAbove: labelAbove,
      errorText: errorText,
      initialValue: initialValue,
      isEnabled: isEnabled,
    );
  }

  static InputComponent multiline({
    required String label,
    String? hint,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    int maxLines = 4,
    bool labelAbove = false,
    String? errorText,
    bool isEnabled = true,
  }) {
    return create(
      label: label,
      hint: hint,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      type: InputType.multiline,
      maxLines: maxLines,
      labelAbove: labelAbove,
      errorText: errorText,
      isEnabled: isEnabled,
    );
  }

  /// Campo de seleção de data/hora. O seletor é aberto pela View em [onTap].
  static InputComponent dateTime({
    required String label,
    required VoidCallback? onTap,
    String? hint,
    String? value,
    bool labelAbove = false,
    String? errorText,
    bool isEnabled = true,
  }) {
    return create(
      label: label,
      hint: hint,
      type: InputType.dateTime,
      displayValue: value,
      onTap: onTap,
      labelAbove: labelAbove,
      errorText: errorText,
      isEnabled: isEnabled,
    );
  }
}
