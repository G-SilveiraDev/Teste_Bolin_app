
import 'package:flutter/material.dart';

enum ButtonType {
  primary,
  secondary,
  outlined,
  text,
}

class ButtonViewModel {
  final String text;
  final ButtonType type;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final bool isLoading;
  final IconData? icon;

  const ButtonViewModel({
    required this.text,
    this.type = ButtonType.primary,
    this.onPressed,
    this.isEnabled = true,
    this.isLoading = false,
    this.icon,
  });
}
