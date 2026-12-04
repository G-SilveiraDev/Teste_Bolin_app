
import 'package:flutter/material.dart';

class SelectionViewModel {
  final String title;
  final String? subtitle;
  final bool isSelected;
  final bool isEnabled;
  final IconData? icon;

  /// Widget opcional exibido à esquerda (ex.: avatar). Tem prioridade sobre [icon].
  final Widget? leading;
  final VoidCallback? onTap;

  const SelectionViewModel({
    required this.title,
    this.subtitle,
    this.isSelected = false,
    this.isEnabled = true,
    this.icon,
    this.leading,
    this.onTap,
  });
}
