
import 'package:flutter/material.dart';

class NavigationItem {
  final String label;
  final IconData icon;

  const NavigationItem({
    required this.label,
    required this.icon,
  });
}

class NavigationViewModel {
  final int selectedIndex;
  final List<NavigationItem> items;
  final ValueChanged<int> onItemSelected;

  const NavigationViewModel({
    required this.selectedIndex,
    required this.items,
    required this.onItemSelected,
  });
}
