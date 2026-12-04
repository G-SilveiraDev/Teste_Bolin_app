
import 'package:flutter/material.dart';

import '../components/buttons/button_component.dart';
import '../view_model/button_view_model.dart';

class ButtonFactory {
  static ButtonComponent create({
    required String text,
    required VoidCallback? onPressed,
    ButtonType type = ButtonType.primary,
    bool isEnabled = true,
    bool isLoading = false,
    IconData? icon,
  }) {
    return ButtonComponent(
      viewModel: ButtonViewModel(
        text: text,
        type: type,
        onPressed: onPressed,
        isEnabled: isEnabled,
        isLoading: isLoading,
        icon: icon,
      ),
    );
  }

  static ButtonComponent primary({
    required String text,
    required VoidCallback? onPressed,
    bool isEnabled = true,
    bool isLoading = false,
    IconData? icon,
  }) {
    return create(
      text: text,
      onPressed: onPressed,
      isEnabled: isEnabled,
      isLoading: isLoading,
      icon: icon,
      type: ButtonType.primary,
    );
  }

  static ButtonComponent secondary({
    required String text,
    required VoidCallback? onPressed,
    bool isEnabled = true,
    bool isLoading = false,
    IconData? icon,
  }) {
    return create(
      text: text,
      onPressed: onPressed,
      isEnabled: isEnabled,
      isLoading: isLoading,
      icon: icon,
      type: ButtonType.secondary,
    );
  }

  static ButtonComponent outlined({
    required String text,
    required VoidCallback? onPressed,
    bool isEnabled = true,
    bool isLoading = false,
    IconData? icon,
  }) {
    return create(
      text: text,
      onPressed: onPressed,
      isEnabled: isEnabled,
      isLoading: isLoading,
      icon: icon,
      type: ButtonType.outlined,
    );
  }

  static ButtonComponent text({
    required String text,
    required VoidCallback? onPressed,
    bool isEnabled = true,
    bool isLoading = false,
    IconData? icon,
  }) {
    return create(
      text: text,
      onPressed: onPressed,
      isEnabled: isEnabled,
      isLoading: isLoading,
      icon: icon,
      type: ButtonType.text,
    );
  }
}
