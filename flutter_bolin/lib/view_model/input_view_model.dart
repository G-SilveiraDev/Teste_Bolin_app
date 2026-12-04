import 'package:flutter/material.dart';

enum InputType {
  text,
  email,
  password,
  number,
  multiline,
  dateTime,
}

class InputViewModel {
  final String label;
  final String? hint;
  final InputType type;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final bool isEnabled;
  final int maxLines;
  final IconData? prefixIcon;

  /// Exibe o rótulo acima do campo (padrão dos wireframes do app).
  /// Quando false, mantém o label flutuante original do Design System.
  final bool labelAbove;

  /// Mensagem de erro controlada pelo ViewModel da tela.
  final String? errorText;

  /// Valor inicial para campos sem controller.
  final String? initialValue;

  /// Valor exibido em campos de seleção (InputType.dateTime).
  final String? displayValue;

  /// Ação ao tocar em campos de seleção (InputType.dateTime).
  final VoidCallback? onTap;

  const InputViewModel({
    required this.label,
    this.hint,
    this.type = InputType.text,
    this.controller,
    this.onChanged,
    this.validator,
    this.isEnabled = true,
    this.maxLines = 1,
    this.prefixIcon,
    this.labelAbove = false,
    this.errorText,
    this.initialValue,
    this.displayValue,
    this.onTap,
  });
}
