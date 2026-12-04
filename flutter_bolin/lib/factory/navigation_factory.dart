
import 'package:flutter/material.dart';

import '../components/navigation/navigation_component.dart';
import '../view_model/navigation_view_model.dart';

class NavigationFactory {
  static NavigationComponent create({
    required int selectedIndex,
    required ValueChanged<int> onItemSelected,
    required List<NavigationItem> items,
  }) {
    return NavigationComponent(
      viewModel: NavigationViewModel(
        selectedIndex: selectedIndex,
        items: items,
        onItemSelected: onItemSelected,
      ),
    );
  }

  static NavigationComponent main({
    required int selectedIndex,
    required ValueChanged<int> onItemSelected,
  }) {
    return create(
      selectedIndex: selectedIndex,
      onItemSelected: onItemSelected,
      items: const [
        NavigationItem(
          label: 'Início',
          icon: Icons.home_outlined,
        ),
        NavigationItem(
          label: 'Meus Bolões',
          icon: Icons.emoji_events_outlined,
        ),
        NavigationItem(
          label: 'Perfil',
          icon: Icons.person_outline,
        ),
      ],
    );
  }
}
