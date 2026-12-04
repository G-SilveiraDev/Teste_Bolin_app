
import 'package:flutter/material.dart';

import '../components/selection/selection_component.dart';
import '../view_model/selection_view_model.dart';
import 'avatar_factory.dart';

class SelectionFactory {
  static SelectionComponent create({
    required String title,
    String? subtitle,
    bool isSelected = false,
    bool isEnabled = true,
    IconData? icon,
    Widget? leading,
    VoidCallback? onTap,
  }) {
    return SelectionComponent(
      viewModel: SelectionViewModel(
        title: title,
        subtitle: subtitle,
        isSelected: isSelected,
        isEnabled: isEnabled,
        icon: icon,
        leading: leading,
        onTap: onTap,
      ),
    );
  }

  /// Opção genérica de palpite (qualquer tipo de evento).
  static SelectionComponent option({
    required String label,
    required bool isSelected,
    VoidCallback? onTap,
  }) {
    return create(
      title: label,
      icon: Icons.how_to_vote_outlined,
      isSelected: isSelected,
      onTap: onTap,
    );
  }

  static SelectionComponent participant({
    required String name,
    required bool isSelected,
    VoidCallback? onTap,
  }) {
    return create(
      title: name,
      icon: Icons.person_outline,
      isSelected: isSelected,
      onTap: onTap,
    );
  }

  static SelectionComponent winner({
    required String name,
    required bool isSelected,
    VoidCallback? onTap,
  }) {
    return create(
      title: name,
      subtitle: 'Selecionar vencedor',
      icon: Icons.emoji_events_outlined,
      isSelected: isSelected,
      onTap: onTap,
    );
  }

  /// Aposta selecionável na tela de encerramento do bolão.
  static SelectionComponent bet({
    required String name,
    required String prediction,
    required String initials,
    required bool isSelected,
    bool isEnabled = true,
    VoidCallback? onTap,
  }) {
    return create(
      title: name,
      subtitle: prediction,
      leading: AvatarFactory.small(initials: initials),
      isSelected: isSelected,
      isEnabled: isEnabled,
      onTap: onTap,
    );
  }
}
